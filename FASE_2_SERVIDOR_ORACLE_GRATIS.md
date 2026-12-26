# Fase 2 — Conseguir y aprovisionar el servidor en Oracle Cloud (Always Free)

*Última verificación: diciembre de 2026 · T3 Code v0.1.17*

> **Ejecutada desde T3 Code.**
> **Objetivo de esta capa:** aprovisionar una máquina virtual ARM64 en **Oracle Cloud** dentro de las cuotas **Always Free** (o `E2.1.Micro` como respaldo), generar el par de claves SSH de forma segura y verificar el primer acceso SSH.

---

## 1. Qué estamos haciendo (en 30 segundos) y quién hace cada parte

En lugar de mantener un ordenador físico encendido 24/7 en casa, usaremos una VM en la nube de **Oracle Cloud** suficiente para alojar webapps, bots y bases de datos ligeras.
- **Clave SSH (`ed25519`):** llave criptográfica de dos mitades (la **pública** se entrega a Oracle y la **privada** se queda en tu PC protegida por frase de paso). Sustituye a las contraseñas.
- **VCN / Security List:** cortafuegos externo de Oracle Cloud; decide qué puertos pueden entrar desde Internet (`80` y `443` para HTTPS, y `22` restringido temporalmente hasta activar Tailscale).

| Tarea | Quién la hace |
| :--- | :--- |
| Generar el par de claves SSH seguras (`ed25519`) y preparar `~/.ssh/` | **T3 Code** (automático, con tu confirmación) |
| Registrarse en Oracle Cloud (`cloud.oracle.com`) y verificar identidad/tarjeta | **Humano** (en el navegador, guiado paso a paso) |
| Crear la instancia Compute y pegar la clave pública | **Humano** (guiado paso a paso) |
| Abrir puertos `80` y `443` (y acotar `22`) en la Security List | **Humano** (guiado paso a paso) |
| Verificar huella del servidor, conexión SSH inicial y paso a Fase 3 | **T3 Code** (automático) |

---

## 2. Límites reales Always Free vs PAYG (verifícalos en tu consola)

La documentación oficial de Oracle presenta una diferencia importante según el tipo de cuenta:

| Modalidad | OCPU-horas / mes | GB-horas / mes | Equivalencia continua 24/7 |
| :--- | :---: | :---: | :--- |
| **Always Free estándar** *(documentación general de Free Tier)* | 1.500 | 9.000 | **2 OCPU / 12 GB RAM** (valor seguro recomendado) |
| **Cuenta de pago (PAYG)** *(lista oficial de precios de Oracle)* | 3.000 | 18.000 | **Hasta 4 OCPU / 24 GB RAM** |

- **Otros recursos Always Free habituales:** hasta **200 GB** de disco conjunto (boot + block volumes; mínimo 47 GB por boot volume), **10 TB/mes** de tráfico saliente (egress), hasta **2 VMs AMD `VM.Standard.E2.1.Micro`** (`x86_64`, 1 GB RAM) y **1 IP pública IPv4 reservada gratis solo mientras esté adjunta** a un recurso activo (si la dejas desadjunta puede generar cargos).
- **Verifica siempre en tu consola** (*Billing & Cost Management → Cost Analysis* y *Governance → Limits, Quotas and Usage*) qué franquicia exacta aparece para tu cuenta antes de confirmar la creación.

> [!WARNING]
> **Reclamación por inactividad en Always Free:** Oracle puede detener o recuperar instancias gratuitas si durante **7 días continuos** coinciden percentil 95 de **CPU < 20 %**, **red < 20 %** y (en Ampere A1) **memoria < 20 %**. Las cuentas **PAYG** están exentas de esta política. **No uses scripts de carga artificial para eludirla:** configura siempre **backups externos cifrados** ([`EXTRA_BACKUPS_Y_RESTAURACION.md`](EXTRA_BACKUPS_Y_RESTAURACION.md)) para no perder datos.

---

## 3. Paso 2.1 — Generar la clave SSH dedicada (sin sobrescribir claves existentes)

Antes de generar nada, comprueba que `~/.ssh/ssh-key-oracle.key` **no exista ya**. Se recomienda **frase de paso (`passphrase`)** junto con `ssh-agent` para que un robo del archivo no permita entrar al servidor.

- **macOS / Linux:**
  ```bash
  mkdir -p ~/.ssh && chmod 700 ~/.ssh
  test -e ~/.ssh/ssh-key-oracle.key && echo "Ya existe: no la sobrescribas" || \
    ssh-keygen -t ed25519 -a 64 -f ~/.ssh/ssh-key-oracle.key -C "oracle-cloud"
  chmod 600 ~/.ssh/ssh-key-oracle.key
  chmod 644 ~/.ssh/ssh-key-oracle.key.pub
  # Cargar en ssh-agent (en macOS añade --apple-use-keychain):
  eval "$(ssh-agent -s)"
  ssh-add ~/.ssh/ssh-key-oracle.key
  cat ~/.ssh/ssh-key-oracle.key.pub
  ```

- **Windows (PowerShell):**
  ```powershell
  $sshDir = "$HOME\.ssh"
  $keyPath = "$sshDir\ssh-key-oracle.key"
  New-Item -ItemType Directory -Force -Path $sshDir | Out-Null
  if (Test-Path $keyPath) {
    Write-Host "Ya existe: no la sobrescribas"
  } else {
    ssh-keygen -t ed25519 -a 64 -f $keyPath -C "oracle-cloud"
    icacls $keyPath /inheritance:r /grant:r "${env:USERNAME}:(R)"
  }
  Get-Content "$keyPath.pub"
  ```

> [!NOTE]
> **Acceso desatendido sin frase de paso:** si necesitas una clave sin `passphrase` (`-N ""`) para automatización consciente, hazlo asumiendo que cualquiera con acceso local al archivo podrá entrar al servidor (en ese caso `-a 64` no aporta protección adicional). La clave privada **nunca** debe entrar en Git ni enviarse por chat.

---

## 4. Paso 2.2 — Crear cuenta en Oracle Cloud Free Tier (Humano)

1. Ve a `https://www.oracle.com/cloud/free/` y crea una cuenta **Oracle Cloud Free Tier**.
2. **Elige bien la Home Region (NO se puede cambiar después):** selecciona la región más cercana a ti (en Europa suelen dar buena latencia *Spain Central (Madrid)*, *Germany Central (Frankfurt)* o *France Central (Paris)*).
3. Completa la verificación de identidad y tarjeta (Oracle hace una retención temporal de ~1 € que devuelve; mientras uses solo recursos dentro de tus cuotas Always Free, el gasto objetivo es **0,00 €/mes**).

---

## 5. Paso 2.3 — Crear la instancia Compute (Ampere A1 ARM64)

En la consola: **Compute → Instances → Create Instance**.

1. **Name:** `servidor-personal` (o el nombre que prefieras).
2. **Image and Shape:**
   - **Image:** `Canonical Ubuntu 24.04` (`aarch64` / ARM64; puedes usar estándar o Minimal).
   - **Shape:** **Ampere (`VM.Standard.A1.Flex`)** → selecciona **`2 OCPUs` y `12 GB RAM`** como configuración conservadora en Always Free estándar (solo elige `4 OCPUs` / `24 GB` si tu cuenta es PAYG y confirmaste esa franquicia en tu consola).
3. **Networking:** crear VCN nueva con **Assign a public IPv4 address** activado. *(Opcional: si quieres IP fija para no depender de cambios tras reinicios, puedes convertirla a **Reserved public IP** mientras permanezca adjunta a la VM.)*
4. **Add SSH keys:** elige **"Paste public keys"** y pega la línea completa de `ssh-key-oracle.key.pub`.
5. **Boot volume:** deja el tamaño por defecto (47 GB) o ajústalo entre **50 y 100 GB** (recuerda que la suma de todos los boot/block volumes no debe superar los **200 GB** Always Free).
6. Pulsa **Create**.

### ¿Qué pasa si aparece `"Out of capacity for shape VM.Standard.A1.Flex"`?

Es frecuente en cuentas Free Tier recién creadas. Sigue este orden:
1. **Sin habilitar facturación:** prueba otro *Availability Domain* (AD-1 / AD-2 / AD-3), prueba `1 OCPU / 6 GB`, espera e inténtalo en otro momento, o arranca con una **`VM.Standard.E2.1.Micro`** (`x86_64`, 1 GB RAM, Always Free) mientras se libera capacidad ARM.
2. **Alternativa voluntaria que habilita facturación — Pay-As-You-Go (PAYG):** en *Billing & Cost Management → Upgrade and Manage Payment* puedes pasar a PAYG. Suelen tener mejor disponibilidad de capacidad y quedan exentas de reclamación por inactividad, **pero PAYG habilita cargos reales si creas recursos fuera de las franquicias gratuitas**.
   - **Si decides activar PAYG:** crea una alerta en *Billing & Cost Management → Budgets* (p. ej. **1 €** con aviso al 50 %). Ten en cuenta que **los presupuestos de OCI son avisos evaluados aproximadamente cada 24 horas, no un corte automático de gasto**; revisa también periódicamente los recursos activos y cuotas facturables.

---

## 6. Paso 2.4 — Configurar puertos en la VCN (Security List)

Dentro de la ficha de la instancia → **Subnet** (*Primary VNIC*) → **Default Security List**:
1. Añade estas dos reglas de entrada (*Add Ingress Rules*):
   - **HTTP:** Source CIDR `0.0.0.0/0`, Protocol `TCP`, Destination Port Range `80`.
   - **HTTPS:** Source CIDR `0.0.0.0/0`, Protocol `TCP`, Destination Port Range `443`.
2. **SSH (puerto `22`):** si ya conoces tu IP pública doméstica actual, restringe temporalmente la regla del puerto `22` a `<TU_IP>/32` en lugar de `0.0.0.0/0`. En la Fase 3 cerraremos el puerto `22` público una vez que funcione **Tailscale**.

---

## 7. Paso 2.5 — Verificación inicial de conexión y huella del servidor

Pasa a T3 Code la **IP Pública IPv4** de la instancia (no es un secreto, pero no la publiques en repos públicos). Comprueba primero la **huella de la clave del servidor** desde la consola web de Oracle (*Instance details → Console connection* o logs de arranque si está disponible) antes de aceptar la primera conexión.

```bash
ssh -i ~/.ssh/ssh-key-oracle.key ubuntu@<IP_PUBLICA_ORACLE> \
  "uname -m && grep PRETTY_NAME /etc/os-release && nproc && free -h && df -h /"
```

### Criterio de salida de Fase 2
- [ ] Arquitectura esperada confirmada: **`aarch64`** (Ampere A1) o **`x86_64`** (si elegiste `E2.1.Micro`), con Ubuntu 24.04, núcleos/RAM y disco previstos.
- [ ] Puertos `80` y `443` añadidos en la Security List de la VCN (y puerto `22` acotado si fue posible).
- [ ] Clave privada protegida en `~/.ssh/` (fuera de Git).
- [ ] Listo para pasar a [`FASE_3_RED_SEGURA_Y_STACK_BASE.md`](FASE_3_RED_SEGURA_Y_STACK_BASE.md).
