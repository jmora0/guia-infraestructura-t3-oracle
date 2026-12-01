# Fase 3 — Red Segura (Tailscale + SSH) y Stack Base (Docker + DNS + Caddy HTTPS)

> **Ejecutada casi al 100 % de forma autónoma por T3 Code.**
> **Objetivo de esta capa:** transformar la VM recién creada en un servidor de producción seguro, accesible en privado con `ssh oracle` vía Tailscale, con HTTPS automático sobre dominio gratuito, despliegue en 1 comando y backups nocturnos.

---

## Prompt para iniciar Fase 3 en T3 Code

```text
Lee `docs/guia/FASE_3_RED_SEGURA_Y_STACK_BASE.md` y ejecuta toda la configuración del servidor Oracle paso a paso de forma autónoma.
Antes de cada capa (Tailscale/SSH, Docker, DuckDNS/Caddy, deploy.sh), explícame en 2-3 líneas sencillas qué hace esa pieza y por qué la instalamos.
Pídeme intervención solo cuando necesites que haga clic en un enlace de login (Tailscale) o que te dé mi subdominio/token de DuckDNS.
Al terminar, verifica cada componente y actualiza `ESTADO.md`.
```

---

## 0. Qué es cada pieza que vamos a instalar (en 30 segundos)

- **Tailscale:** crea una VPN privada cifrada entre tu PC y tu servidor Oracle. Te permite entrar por SSH usando una IP privada (`100.x.y.z`) como si el servidor estuviera en tu mesa, sin exponer tu acceso de administración a Internet.
- **Docker + `proxy_net`:** empaqueta cada app en su propio contenedor aislado para que nunca rompan el sistema operativo ni choquen entre sí. La red `proxy_net` permite que Caddy hable en privado con tus apps sin abrir puertos al exterior.
- **DuckDNS:** te da un subdominio gratuito (`miservidor.duckdns.org`) apuntando siempre a tu servidor.
- **Caddy:** es la "puerta de entrada" web (proxy inverso). Recibe el tráfico HTTPS, renueva automáticamente los certificados SSL (el candado verde) y redirige cada ruta (`/miapp/`) a su contenedor correspondiente.

---

## 1. Capa de Red Privada: Tailscale + SSH endurecido

### 1.1 Instalar Tailscale en el PC del usuario y en Oracle
1. **En el PC:** instalar Tailscale (`winget install Tailscale.Tailscale` en Windows, `brew install --cask tailscale` en macOS, o `curl -fsSL https://tailscale.com/install.sh | sh` en Linux) e iniciar sesión (puede usar su propia cuenta Google).
2. **En Oracle (ejecutado por T3 Code por SSH):**
   ```bash
   ssh -i ~/.ssh/ssh-key-oracle.key ubuntu@<IP_PUBLICA> "curl -fsSL https://tailscale.com/install.sh | sh && sudo tailscale up"
   ```
   T3 Code mostrará al usuario la URL de autorización de Tailscale (`https://login.tailscale.com/a/...`) para que la apruebe con 1 clic en su navegador.
3. Obtener la IP privada Tailscale del servidor (`100.x.y.z`):
   ```bash
   ssh -i ~/.ssh/ssh-key-oracle.key ubuntu@<IP_PUBLICA> "tailscale ip -4"
   ```

### 1.2 Configurar alias `ssh oracle` en el PC (T3 Code lo escribe)
Añadir (sin sobrescribir otros hosts) en `~/.ssh/config`:

```sshconfig
Host oracle
  HostName 100.x.y.z
  User ubuntu
  IdentityFile ~/.ssh/ssh-key-oracle.key
  IdentitiesOnly yes
  StrictHostKeyChecking accept-new
```
*(Si se creó un usuario propio en Oracle en lugar de `ubuntu`, cambiar `User` por ese usuario.)*

Verificar conexión directa por Tailscale:
```bash
ssh oracle "hostname && tailscale ip -4"
```

### 1.3 Endurecimiento de SSH y Firewall en Oracle (T3 Code lo ejecuta)
1. Confirmar que el login por contraseña está deshabilitado (`PasswordAuthentication no`) e instalar `fail2ban` + actualizaciones básicas:
   ```bash
   ssh oracle "sudo apt update && sudo apt install -y fail2ban curl ca-certificates git && sudo systemctl enable --now fail2ban"
   ```
2. **Abrir puertos 80 y 443 en el firewall interno (`iptables`) de Ubuntu en Oracle Cloud:**
   > **Tropiezo clásico de Oracle Cloud:** aunque abras 80 y 443 en la Security List web, las imágenes Ubuntu de Oracle traen reglas `iptables` internas (`netfilter-persistent`) que bloquean 80/443 por defecto.

   T3 Code debe comprobar `sudo iptables -L INPUT -n --line-numbers` y añadir reglas `ACCEPT` para `80/tcp` y `443/tcp` **antes** de cualquier regla `REJECT`, y persistirlas:
   ```bash
   ssh oracle "sudo iptables -I INPUT 6 -m state --state NEW -p tcp --dport 80 -j ACCEPT && sudo iptables -I INPUT 6 -m state --state NEW -p tcp --dport 443 -j ACCEPT && sudo netfilter-persistent save"
   ```
3. **Opcional (máxima seguridad):** una vez comprobado que `ssh oracle` por Tailscale funciona de forma estable tras un reinicio, el usuario puede eliminar la regla de entrada del puerto `22` en la Security List pública de OCI (dejando SSH accesible solo por Tailscale, con la consola serie de OCI como respaldo de emergencia).

---

## 2. Capa de Contenedores: Docker Engine + red `proxy_net`

T3 Code instala Docker oficial en Oracle (ARM64) y crea la estructura estándar `/home/<usuario>/apps/`:

```bash
ssh oracle '
  curl -fsSL https://get.docker.com | sh
  sudo usermod -aG docker "$USER"
  mkdir -p ~/apps/caddy ~/apps/duckdns
'
```
*(Al reconectar una nueva sesión SSH se aplica el grupo `docker`.)*

Crear la red externa compartida por el proxy inverso y todas las futuras webapps:
```bash
ssh oracle "docker network create proxy_net || true"
```

---

## 3. Capa DNS + HTTPS Automático: DuckDNS + Caddy

### 3.1 DNS dinámico gratuito (DuckDNS)
1. El usuario entra en `https://www.duckdns.org` (login con Google o GitHub), elige un subdominio libre (ej. `miservidor` → `miservidor.duckdns.org`) y apunta inicialmente a la IP pública de Oracle (o deja que el contenedor la actualice).
2. El usuario entrega a T3 Code su **subdominio** y su **token** (el token se guarda **solo en el servidor**, en `/home/<usuario>/apps/duckdns/.env` con permisos `chmod 600`, nunca en Git).

`/home/<usuario>/apps/duckdns/docker-compose.yml`:
```yaml
services:
  duckdns:
    image: lscr.io/linuxserver/duckdns:latest
    container_name: duckdns
    network_mode: host
    env_file:
      - .env
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=Europe/Madrid
    restart: unless-stopped
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
```
Con `/home/<usuario>/apps/duckdns/.env` (`chmod 600`):
```dotenv
SUBDOMAINS=miservidor
TOKEN=TU_TOKEN_DUCKDNS
```
*(Alternativa con dominio propio: usar Cloudflare DNS apuntando un registro `A` a la IP pública de Oracle.)*

### 3.2 Proxy Inverso y Certificados SSL Automáticos (Caddy)

`/home/<usuario>/apps/caddy/docker-compose.yml`:
```yaml
services:
  caddy:
    image: caddy:latest
    container_name: caddy
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile
      - ./caddy_data:/data
      - ./caddy_config:/config
    networks:
      - proxy_net
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

networks:
  proxy_net:
    external: true
```

`/home/<usuario>/apps/caddy/Caddyfile` (plantilla base endurecida):
```caddyfile
miservidor.duckdns.org {
    header {
        Strict-Transport-Security "max-age=31536000; includeSubDomains"
        X-Content-Type-Options "nosniff"
        X-Frame-Options "SAMEORIGIN"
        Referrer-Policy "strict-origin-when-cross-origin"
        -Server
    }

    # Respuesta de comprobación inicial (reemplazar o añadir tus apps debajo)
    respond /health "OK" 200

    # Ejemplo para futuras apps conectadas a proxy_net:
    # redir /miapp /miapp/
    # handle_path /miapp/* {
    #     reverse_proxy miapp:8000
    # }
}
```

Levantar ambos servicios y verificar HTTPS:
```bash
ssh oracle "cd ~/apps/duckdns && docker compose up -d && cd ~/apps/caddy && docker compose up -d && docker ps"
curl -I https://miservidor.duckdns.org/health
```
Debe responder `HTTP/2 200` con certificado TLS válido de Let's Encrypt.

---

## 4. Script de Despliegue en 1 Comando (`scripts/deploy.sh`) y Cómo Publicar tus Apps Web

T3 Code crea `scripts/deploy.sh` dentro de tu proyecto `~/proyectos/servidor-oracle/` para desplegar cualquier futura aplicación web o bot al servidor Oracle **sin necesitar `rsync`**, preservando `.env` y `data/` en el servidor y protegiendo la infraestructura crítica (`caddy`, `duckdns`):

```bash
#!/usr/bin/env bash
# Despliegue seguro de una app local hacia oracle:~/apps/<app>/
# Usa tar sobre SSH (preserva .env y data/ en remoto).
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Uso: $0 <app> [--dry-run] [--force]" >&2
  exit 2
fi

APP="$1"
shift
DRY_RUN=false
FORCE=false

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --force)   FORCE=true ;;
    *) echo "Opción desconocida: $arg" >&2; exit 2 ;;
  esac
done

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="${ROOT_DIR}/${APP}"

if [[ ! -d "$SRC_DIR" || ! -f "${SRC_DIR}/docker-compose.yml" ]]; then
  echo "Error: '${APP}' no es una app válida con docker-compose.yml en ${ROOT_DIR}" >&2
  exit 1
fi

if [[ "$APP" == "caddy" || "$APP" == "duckdns" ]] && [[ "$FORCE" != "true" ]]; then
  echo "Bloqueado: '${APP}' es infraestructura crítica. Usa --force solo tras petición explícita." >&2
  exit 1
fi

TAR_EXCLUDES=(
  --exclude=".env"
  --exclude="data"
  --exclude="data/*"
  --exclude="__pycache__"
  --exclude="*.pyc"
  --exclude=".git"
  --exclude=".venv"
  --exclude=".DS_Store"
)

if [[ "$DRY_RUN" == "true" ]]; then
  echo "[DRY-RUN] Archivos que se enviarían de '${APP}' hacia oracle:~/apps/${APP}/:"
  tar "${TAR_EXCLUDES[@]}" -cvf /dev/null -C "${SRC_DIR}" .
  exit 0
fi

echo "Sincronizando '${APP}' hacia oracle:~/apps/${APP}/..."
tar "${TAR_EXCLUDES[@]}" -czf - -C "${SRC_DIR}" . | ssh oracle "mkdir -p ~/apps/${APP} && tar -xzf - -C ~/apps/${APP}/ && cd ~/apps/${APP} && docker compose up -d --build && docker compose ps"
```

### Cómo publicar cualquier nueva aplicación web en tu subdominio DuckDNS
Una vez montada esta base, crear y publicar una nueva app web (p. ej. `https://miservidor.duckdns.org/miapp/`) son siempre **3 pasos mecánicos que hace T3 Code por ti**:
1. Crear la carpeta `~/proyectos/servidor-oracle/miapp/` con su código, `Dockerfile` y `docker-compose.yml` conectado a la red externa `proxy_net` (con puerto opcional solo en `127.0.0.1`).
2. Añadir la ruta en `/home/<usuario>/apps/caddy/Caddyfile` y recargar Caddy (`docker exec caddy caddy reload --config /etc/caddy/Caddyfile`):
   ```caddyfile
   redir /miapp /miapp/
   handle_path /miapp/* {
       reverse_proxy miapp:8000
   }
   ```
3. Desplegar con `./scripts/deploy.sh miapp` y verificar `https://miservidor.duckdns.org/miapp/` (HTTPS ya funciona automáticamente para todas las rutas bajo tu subdominio DuckDNS).

---

## 5. Estándar de Seguridad para Todas las Futuras Apps en Oracle

Cuando T3 Code cree cualquier app nueva para Oracle, debe aplicar siempre estas reglas:
1. **Puertos en `127.0.0.1`:** publicar puertos solo en loopback (`127.0.0.1:8090:8000`) o no publicar puertos y exponerla exclusivamente a través de `caddy` dentro de la red `proxy_net`. Nunca exponer servicios internos en `0.0.0.0`.
2. **Secretos estrictos en `.env` (`chmod 600`):** nunca poner contraseñas/claves fallback hardcodeadas en código ni incluir `.env` en la imagen Docker (usar `.dockerignore` + `COPY` explícito).
3. **Rotación de logs y `healthcheck`:** todos los `docker-compose.yml` deben incluir `logging: json-file (10m × 3)` y `healthcheck`.
4. **Backups nocturnos (recomendado):** instalar `rclone` en Oracle y programar un `cron` diario (`0 3 * * *`) con `set -euo pipefail`, `umask 077` y `trap cleanup EXIT` que haga snapshots consistentes de SQLite (`sqlite3.Connection.backup()` en Python), empaquete `~/apps/` en un `.tar.gz` temporal y lo suba a Google Drive/OneDrive borrando copias antiguas (>5 días) **solo si la subida tuvo éxito**.

---

### Criterio de salida de Fase 3
- [ ] `ssh oracle` conecta sin contraseña vía Tailscale (`100.x.y.z`).
- [ ] Docker + red `proxy_net` operativos.
- [ ] `https://<subdominio>.duckdns.org/health` responde `200 OK` con HTTPS válido.
- [ ] `scripts/deploy.sh` creado y con permisos de ejecución (`chmod +x`).
- [ ] Listo para pasar a [`FASE_4_API_PRO_GITHUB_Y_MODELO_PROYECTOS.md`](FASE_4_API_PRO_GITHUB_Y_MODELO_PROYECTOS.md).
