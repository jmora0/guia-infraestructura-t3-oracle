# Fase 3 — Red Segura (Tailscale + SSH) y Stack Base (Docker + DNS + Caddy HTTPS)

*Última verificación: diciembre de 2026 · T3 Code v0.1.17*

> **Ejecutada casi por completo desde T3 Code.**
> **Objetivo de esta capa:** convertir la VM de Oracle en un servidor endurecido, accesible en privado con `ssh oracle` vía Tailscale, con Docker oficial, HTTPS automático sobre un subdominio gratuito y despliegue con rollback.

---

## Prompt para iniciar Fase 3 en T3 Code

*(Ejecútalo desde `infraestructura-local` o `servidor-oracle`.)*

```text
Lee `../guia-infraestructura-t3-oracle/FASE_3_RED_SEGURA_Y_STACK_BASE.md` y ejecuta la configuración del servidor Oracle paso a paso.
- Antes de cada capa (Tailscale/SSH, Firewall/Swap, Docker, DuckDNS/Caddy, deploy.sh), explícame en 2-3 líneas qué hace y por qué la instalamos.
- Pídeme intervención solo para aprobar el login de Tailscale o introducir mi token de DuckDNS mediante un canal privado (entrada privada de secretos de T3 o edición directa por SSH; nunca te lo pasaré en claro por el chat).
- Pide mi confirmación antes de modificar reglas SSH/firewall críticas o cerrar el puerto 22 público.
- Si uso otro proveedor DNS/dominio, otra distro Linux o alguna herramienta/comando cambió de versión, adapta la receta a una alternativa equivalente y segura explicándome el motivo (sin exponer secretos ni eludir controles).
- Al terminar, verifica cada componente y actualiza `ESTADO.md`.
```

---

## 0. Qué es cada pieza que vamos a instalar

- **Tailscale:** VPN privada cifrada entre tu PC y Oracle (`100.x.y.z`), sin exponer el acceso de administración a Internet.
- **Docker + `proxy_net`:** aísla cada app en su contenedor. `proxy_net` permite que Caddy hable en privado con las apps sin exponer puertos internos.
- **DuckDNS:** subdominio gratuito (`miservidor.duckdns.org`) apuntando siempre a tu IP pública de Oracle.
- **Caddy:** proxy inverso que gestiona certificados TLS automáticos y enruta cada app (`/miapp/`) a su contenedor.

---

## 1. Capa de Red Privada: Tailscale + SSH endurecido

### 1.1 Instalar Tailscale en tu PC y en Oracle
1. **En tu PC:**
   - **macOS (Homebrew):** `brew install --cask tailscale-app` *(o App Store / instalador oficial).*
   - **Windows (PowerShell):** `winget install Tailscale.Tailscale`
   - **Linux:** `curl -fsSL https://tailscale.com/install.sh | sh`
   Inicia sesión en la app con tu cuenta.
2. **En Oracle** *(instalando primero `curl` y `ca-certificates` por si la imagen es Minimal)*:
   ```bash
   ssh -i ~/.ssh/ssh-key-oracle.key ubuntu@<IP_PUBLICA> \
     "sudo apt update && sudo apt install -y curl ca-certificates && curl -fsSL https://tailscale.com/install.sh | sh && sudo tailscale up"
   ```
   Aprueba la URL de autorización (`https://login.tailscale.com/a/...`) en tu navegador.
3. Obtén la IP privada Tailscale (`100.x.y.z`):
   ```bash
   ssh -i ~/.ssh/ssh-key-oracle.key ubuntu@<IP_PUBLICA> "tailscale ip -4"
   ```

### 1.2 Configurar alias `ssh oracle` en tu PC
Añade (sin sobrescribir otros hosts) en `~/.ssh/config`:

```sshconfig
Host oracle
  HostName 100.x.y.z
  User ubuntu
  IdentityFile ~/.ssh/ssh-key-oracle.key
  IdentitiesOnly yes
```

Verifica conexión directa por Tailscale:
```bash
ssh oracle "hostname && tailscale ip -4"
```

### 1.3 Endurecimiento de SSH, `fail2ban` y Firewall (`iptables`)

1. **Actualizar sistema y verificar SSH + `fail2ban` en Ubuntu 24.04:**
   Ubuntu 24.04 no instala `rsyslog` ni `/var/log/auth.log` por defecto, así que `fail2ban` necesita el backend **`systemd`** (`python3-systemd`).
   ```bash
   ssh oracle "sudo apt update && sudo apt upgrade -y && sudo apt install -y fail2ban python3-systemd curl ca-certificates git"
   ssh oracle "sudo sshd -t && sudo sshd -T | grep -E '^(passwordauthentication|kbdinteractiveauthentication|permitrootlogin) '"
   ```
   Confirma que aparece `passwordauthentication no` (si cambiaste algo en `/etc/ssh/sshd_config.d/`, valida antes con `sudo sshd -t` y recarga `ssh`). Comprueba la cárcel SSH de `fail2ban`:
   ```bash
   ssh oracle "sudo systemctl enable --now fail2ban && sudo fail2ban-client status sshd"
   ```

2. **Abrir `80/tcp` y `443/tcp` en el `iptables` de Oracle (sin números de línea fijos):**
   > **Tropiezo clásico de Oracle Cloud:** las imágenes Ubuntu de Oracle traen reglas `iptables` internas (`netfilter-persistent`) que bloquean `80` y `443` aunque estén abiertos en la Security List web. **No uses un número de línea fijo**: detecta primero la posición real del `REJECT`.

   ```bash
   ssh oracle 'sudo bash -euo pipefail -c '\''
     sudo apt install -y iptables-persistent
     for port in 80 443; do
       if ! sudo iptables -C INPUT -p tcp --dport "$port" -m conntrack --ctstate NEW -j ACCEPT 2>/dev/null; then
         reject_line="$(sudo iptables -L INPUT -n --line-numbers | awk "/REJECT/ {print \$1; exit}")"
         if [[ -n "$reject_line" ]]; then
           sudo iptables -I INPUT "$reject_line" -p tcp --dport "$port" -m conntrack --ctstate NEW -j ACCEPT
         else
           sudo iptables -A INPUT -p tcp --dport "$port" -m conntrack --ctstate NEW -j ACCEPT
         fi
       fi
     done
     sudo netfilter-persistent save
     sudo iptables -L INPUT -n --line-numbers
   '\'''
   ```
   > [!NOTE]
   > **Cómo interactúa Docker con el firewall:** Docker gestiona sus propias reglas en las cadenas `FORWARD` y `DOCKER-USER` cuando publicas puertos en contenedores. Revisar solo `INPUT` no basta para saber qué contenedores están expuestos: por eso todas las apps deben enlazar puertos solo a `127.0.0.1` o ir sin puertos publicados dentro de `proxy_net`.

3. **Cerrar puerto `22` público (recomendado tras comprobar estabilidad):**
   Cuando hayas confirmado que `ssh oracle` vía Tailscale sigue funcionando incluso **después de reiniciar la VM**, puedes quitar la regla de entrada del puerto `22` en la Security List pública de OCI (dejando la consola serie de OCI como respaldo).

### 1.4 Swap opcional (recomendado con 1–12 GB de RAM o builds Docker)
Comprueba si ya existe swap (`swapon --show`) y cuánto espacio libre queda en `/` (`df -h /`). Si no hay swap y tienes margen en disco, puedes añadir un archivo swap de **2–4 GiB** (`vm.swappiness=10`):

```bash
ssh oracle 'sudo bash -euo pipefail -c '\''
  if ! swapon --show | grep -q .; then
    sudo fallocate -l 4G /swapfile
    sudo chmod 600 /swapfile
    sudo mkswap /swapfile
    sudo swapon /swapfile
    grep -q "^/swapfile " /etc/fstab || echo "/swapfile none swap sw 0 0" | sudo tee -a /etc/fstab >/dev/null
    echo "vm.swappiness=10" | sudo tee /etc/sysctl.d/99-swap.conf >/dev/null
    sudo sysctl -p /etc/sysctl.d/99-swap.conf
  fi
  swapon --show && free -h
'\'''
```

---

## 2. Capa de Contenedores: Docker Engine (APT oficial) + red `proxy_net`

Instala Docker desde el **repositorio APT oficial** (más seguro y mantenible que ejecutar un script remoto con `curl | sh`):

```bash
ssh oracle 'sudo bash -euo pipefail -c '\''
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc
  . /etc/os-release
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu ${VERSION_CODENAME} stable" | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
  sudo apt update
  sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  sudo usermod -aG docker "$SUDO_USER"
'\'''
```

> [!WARNING]
> **Privilegio del grupo `docker`:** pertenecer al grupo `docker` equivale a tener permisos de **`root`** sobre el servidor. Úsalo solo en tu cuenta de administración personal y mantén contenedores sin privilegios innecesarios.

Cierra y vuelve a abrir la sesión SSH para aplicar el grupo `docker`, verifica versiones y crea la red `proxy_net`:
```bash
ssh oracle 'docker --version && docker compose version && mkdir -p ~/apps/caddy/conf ~/apps/duckdns'
ssh oracle 'docker network inspect proxy_net >/dev/null 2>&1 || docker network create proxy_net'
```

---

## 3. Capa DNS + HTTPS Automático: DuckDNS + Caddy

### 3.1 DNS dinámico gratuito (DuckDNS)
1. Regístrate en `https://www.duckdns.org`, crea un subdominio libre (ej. `miservidor` → `miservidor.duckdns.org`).
2. **Introduce el token de forma privada** (por ejemplo, abriendo `ssh -t oracle "nano ~/apps/duckdns/.env"` y guardando `chmod 600`), **nunca en texto plano en el chat ni en Git**.

`/home/<usuario>/apps/duckdns/.env` (`chmod 600`):
```dotenv
SUBDOMAINS=miservidor
TOKEN=TU_TOKEN_DUCKDNS
DUCKDNS_UID=1000
DUCKDNS_GID=1000
TZ=UTC
```
*(Sustituye `DUCKDNS_UID`/`DUCKDNS_GID` por la salida de `id -u` / `id -g` en Oracle y `TZ` por tu zona horaria, ej. `Europe/Madrid`.)*

`/home/<usuario>/apps/duckdns/docker-compose.yml`:
```yaml
services:
  duckdns:
    image: lscr.io/linuxserver/duckdns:latest
    container_name: duckdns
    env_file:
      - .env
    environment:
      - PUID=${DUCKDNS_UID:-1000}
      - PGID=${DUCKDNS_GID:-1000}
      - TZ=${TZ:-UTC}
    healthcheck:
      test: ["CMD-SHELL", "pgrep -x crond >/dev/null || exit 1"]
      interval: 1m
      timeout: 5s
      retries: 3
      start_period: 30s
    restart: unless-stopped
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
```
Arranca DuckDNS y **comprueba que el dominio ya resuelve a la IP pública de Oracle** antes de levantar Caddy:
```bash
ssh oracle "cd ~/apps/duckdns && docker compose up -d --wait && getent hosts miservidor.duckdns.org"
```

### 3.2 Proxy inverso y HTTPS automático (Caddy)

Monta el **directorio `./conf:/etc/caddy:ro`** (no el archivo `Caddyfile` suelto) para evitar que el contenedor siga leyendo un inodo antiguo cuando un editor reescribe el archivo de forma atómica.

`/home/<usuario>/apps/caddy/docker-compose.yml`:
```yaml
services:
  caddy:
    image: caddy:2
    container_name: caddy
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./conf:/etc/caddy:ro
      - ./caddy_data:/data
      - ./caddy_config:/config
    networks:
      - proxy_net
    healthcheck:
      test: ["CMD", "wget", "-qO-", "http://127.0.0.1:2019/config/"]
      interval: 30s
      timeout: 5s
      retries: 3
      start_period: 15s
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

networks:
  proxy_net:
    external: true
```

`/home/<usuario>/apps/caddy/conf/Caddyfile`:
```caddyfile
miservidor.duckdns.org {
    encode zstd gzip

    header {
        X-Content-Type-Options "nosniff"
        X-Frame-Options "SAMEORIGIN"
        Referrer-Policy "strict-origin-when-cross-origin"
        -Server
        # Activa HSTS largo solo cuando ya hayas validado tu dominio HTTPS:
        # Strict-Transport-Security "max-age=31536000; includeSubDomains"
    }

    # Respuesta de comprobación inicial
    respond /health "OK" 200

    # Ejemplo para futuras apps en proxy_net:
    # - handle_path RECORTA el prefijo /miapp/ (la app debe aceptar rutas relativas o base path)
    # - handle CONSERVA el prefijo /miapp/ (si la app ya escucha en /miapp/)
    # redir /miapp /miapp/
    # handle_path /miapp/* {
    #     request_body {
    #         max_size 10MB
    #     }
    #     reverse_proxy miapp:8000
    # }
}
```

Valida la configuración antes de levantar Caddy y espera unos segundos a la emisión del certificado TLS:
```bash
ssh oracle "cd ~/apps/caddy && docker compose up -d --wait && docker exec caddy caddy validate --config /etc/caddy/Caddyfile"
```
Verifica respuesta HTTPS y contenido (en Windows PowerShell 5.1 usa **`curl.exe`** en lugar de `curl`):
```bash
curl -fsS --retry 6 --retry-delay 5 --retry-all-errors https://miservidor.duckdns.org/health
```
Debe devolver `OK` con certificado TLS válido.

---

## 4. Despliegue en 1 comando (`deploy.sh`) y primera app verificable

No copiamos el script aquí para mantener una **única fuente**: usa siempre [`plantillas/deploy.sh`](plantillas/deploy.sh) copiado en `~/proyectos/servidor-oracle/scripts/deploy.sh` (`chmod +x`).

Qué incluye el `deploy.sh` endurecido:
- Validación estricta del nombre de app (evita *path traversal* y metacaracteres) y bloqueo por defecto de `caddy` y `duckdns`.
- Exclusión ampliada de `.env*`, claves, bases SQLite y carpetas de datos (`data/`, `outputs/`, `renders/`, `busquedas/`).
- Preflight local (avisa si hay `Dockerfile` sin `.dockerignore` o puertos publicados sin `127.0.0.1:`) y validación de Compose si Docker existe en local.
- Bloqueo anti-despliegues concurrentes (`flock`), etiquetado automático `:rollback-prev`, `docker compose up -d --build --wait` y reversión con `./scripts/deploy.sh <app> --rollback`.
- *En Windows:* ejecuta `deploy.sh` desde **WSL2** o **Git Bash** (verificando que tenga acceso a tu clave SSH y alias `oracle`).

### Checklist para publicar tu primera app ARM64
1. Crea `~/proyectos/servidor-oracle/miapp/` con `Dockerfile` compatible con `linux/arm64` (o `amd64` en `E2.1.Micro`), `.dockerignore` copiado de [`plantillas/dockerignore.template`](plantillas/dockerignore.template), `docker-compose.yml` conectado a `proxy_net`, `healthcheck`, rotación de logs y persistencia en `./data`.
2. Ensaya sin tocar Oracle: `./scripts/deploy.sh miapp --dry-run`.
3. Despliega: `./scripts/deploy.sh miapp`.
4. Añade la ruta en `~/apps/caddy/conf/Caddyfile`, valida y recarga:
   ```bash
   ssh oracle "docker exec caddy caddy validate --config /etc/caddy/Caddyfile && docker exec caddy caddy reload --config /etc/caddy/Caddyfile"
   ```
5. Verifica HTTPS, persistencia tras `docker compose restart` y ten a mano `./scripts/deploy.sh miapp --rollback`.

---

## 5. Estándar de Seguridad para Todas tus Apps en Oracle

1. **Puertos en `127.0.0.1` o solo internos en `proxy_net`:** nunca publiques puertos de apps en `0.0.0.0`.
2. **Secretos estrictos en `.env` (`chmod 600`):** sin contraseñas fallback en código y usando `.dockerignore` + `COPY` explícito.
3. **Cabecera `X-Forwarded-For`:** si una app limita intentos de login por IP, confía en `X-Forwarded-For` **solo** cuando la petición proceda de Caddy dentro de `proxy_net`.
4. **Rotación de logs y `healthcheck`:** todos los Compose deben definir `logging: json-file (10m × 3)` y `healthcheck`.
5. **Backups cifrados y verificados:** antes de guardar datos importantes, configura copias nocturnas con [`EXTRA_BACKUPS_Y_RESTAURACION.md`](EXTRA_BACKUPS_Y_RESTAURACION.md).

---

### Criterio de salida de Fase 3
- [ ] `ssh oracle` conecta por Tailscale (`100.x.y.z`), `PasswordAuthentication no` confirmado y `fail2ban` activo con backend `systemd`.
- [ ] `iptables` permite `80` y `443` antes de `REJECT` y persiste tras reinicio.
- [ ] Docker APT oficial + red `proxy_net` operativos.
- [ ] `https://<subdominio>.duckdns.org/health` devuelve `OK` con TLS válido.
- [ ] `scripts/deploy.sh` copiado desde [`plantillas/deploy.sh`](plantillas/deploy.sh) y ejecutable.
- [ ] Listo para pasar a [`FASE_4_API_PRO_GITHUB_Y_MODELO_PROYECTOS.md`](FASE_4_API_PRO_GITHUB_Y_MODELO_PROYECTOS.md) y [`EXTRA_BACKUPS_Y_RESTAURACION.md`](EXTRA_BACKUPS_Y_RESTAURACION.md).
