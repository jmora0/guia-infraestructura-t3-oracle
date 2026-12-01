# Fase 2 — Conseguir y aprovisionar el servidor gratuito en Oracle Cloud (Always Free)

> **Ejecutada desde T3 Code.**
> **Objetivo de esta capa:** conseguir una máquina virtual **gratuita para siempre** en Oracle Cloud (`VM.Standard.A1.Flex` ARM64 con hasta **4 OCPU y 24 GB de RAM**, o `E2.1.Micro` como respaldo), generar el par de claves SSH desde T3 Code y verificar el primer acceso SSH.

---

## 1. Qué estamos haciendo (en 30 segundos) y quién hace cada parte

En lugar de comprar un ordenador físico encendido 24/7 en casa, vamos a usar una máquina virtual gratuita de **Oracle Cloud** con **4 núcleos ARM64 y 24 GB de RAM** (más que suficiente para alojar decenas de webapps, bots y bases de datos).
- **Clave SSH (`ed25519`):** es como una llave física criptográfica de dos mitades (la **pública** se la damos a Oracle y la **privada** se queda en tu PC). Sustituye a las contraseñas y hace imposible los ataques por fuerza bruta.
- **VCN / Security List:** es el cortafuegos externo de Oracle Cloud; decide qué puertos pueden entrar desde Internet (`80` y `443` para web HTTPS).

| Tarea | Quién la hace |
| :--- | :--- |
| Generar el par de claves SSH seguras (`ed25519`) y preparar `~/.ssh/` | **T3 Code** (automático) |
| Registrarse en Oracle Cloud (`cloud.oracle.com`) y verificar identidad/tarjeta | **Humano** (en el navegador, guiado paso a paso por T3 Code) |
| Crear la instancia Compute y pegar la clave pública que te entrega T3 Code | **Humano** (guiado paso a paso) |
| Abrir puertos `80` y `443` en la VCN / Security List de Oracle | **Humano** (guiado paso a paso) |
| Probar la conexión SSH inicial y dejar listo el paso a Fase 3 | **T3 Code** (automático) |

---

## 2. Paso 2.1 — Generar la clave SSH desde tu PC (T3 Code lo ejecuta)

Antes de entrar en la consola de Oracle, **T3 Code debe generar una clave SSH Ed25519 dedicada** (nunca reutilizar claves genéricas sin control):

```bash
mkdir -p ~/.ssh
ssh-keygen -t ed25519 -a 64 -f ~/.ssh/ssh-key-oracle.key -C "oracle-cloud" -N ""
chmod 700 ~/.ssh
chmod 600 ~/.ssh/ssh-key-oracle.key
chmod 644 ~/.ssh/ssh-key-oracle.key.pub
cat ~/.ssh/ssh-key-oracle.key.pub
```
*(En Windows PowerShell, `ssh-keygen` viene integrado en Windows 10/11 OpenSSH; T3 Code puede ajustar los permisos ACL con `icacls` si hace falta y mostrarle al usuario el contenido exacto de `ssh-key-oracle.key.pub` listo para copiar.)*

> **Regla de seguridad:** la clave privada (`ssh-key-oracle.key`) **NUNCA** debe copiarse dentro de un repositorio Git. Solo vive en `~/.ssh/`.

---

## 3. Paso 2.2 — Crear cuenta en Oracle Cloud Free Tier (Humano, guiado por T3 Code)

1. Ir a `https://www.oracle.com/cloud/free/` y crear una cuenta **Oracle Cloud Free Tier**.
2. **Elegir bien la Home Region (NO se puede cambiar después):**
   - Si estás en España/Europa, **Spain Central (Madrid)** o **Germany Central (Frankfurt)** / **France Central (Paris)** ofrecen baja latencia.
   - *Nota importante:* Madrid suele tener menos saturación que Frankfurt en ARM, pero si en cualquier región aparece "Out of capacity", lee el aviso de **Pay-As-You-Go (PAYG)** del Paso 2.3.
3. Completar la verificación de tarjeta (Oracle realiza una retención temporal de ~1 € que se devuelve automáticamente; mientras uses solo recursos marcados como **Always Free**, la factura mensual es **0,00 €**).

---

## 4. Paso 2.3 — Crear la instancia Always Free (ARM64 4 OCPU / 24 GB RAM)

En la consola de Oracle Cloud: **Compute → Instances → Create Instance**.

Configuración recomendada (todo dentro de los límites **Always Free**):
1. **Name:** `servidor-personal` (o el nombre que prefieras).
2. **Image and Shape:**
   - **Image:** `Canonical Ubuntu 24.04` (versión `aarch64` / ARM64; preferiblemente estándar o Minimal).
   - **Shape:** **Ampere (`VM.Standard.A1.Flex`)** → seleccionar hasta **4 OCPUs** y **24 GB RAM** (límite gratuito mensual: 3.000 OCPU-horas y 18.000 GB-horas = 1 VM de 4 OCPU + 24 GB RAM encendida 24/7 gratis para siempre).
3. **Networking:**
   - Dejar crear VCN nueva con **Assign a public IPv4 address** activado.
4. **Add SSH keys:**
   - Seleccionar **"Paste public keys"** y pegar la línea completa de `~/.ssh/ssh-key-oracle.key.pub` generada por T3 Code en el Paso 2.1.
5. **Boot volume:**
   - Dejar el tamaño por defecto (47 GB) o subirlo hasta **100–200 GB** (Oracle regala hasta 200 GB totales de Block/Boot Volume Always Free; con **50–100 GB** sobra para Docker + apps + backups temporales).
6. Pulsar **Create**.

### ¿Qué pasa si aparece el error `"Out of capacity for shape VM.Standard.A1.Flex"`?

Es el tropiezo más habitual en cuentas Free Tier recién creadas porque las cuotas gratuitas de ARM se agotan rápido:
- **Solución definitiva recomendada (coste 0 €):** actualizar la cuenta de *Free Tier* a **Pay-As-You-Go (PAYG)** desde **Billing & Cost Management → Upgrade and Manage Payment**.
  - Las cuentas PAYG siguen teniendo **exactamente los mismos recursos Always Free gratis para siempre** (4 OCPU + 24 GB RAM Ampere A1 + 200 GB disco + 10 TB tráfico/mes), pero tienen **prioridad de capacidad** y suelen crear la VM ARM al primer intento.
  - **Salvaguarda obligatoria tras pasar a PAYG:** ir a **Billing & Cost Management → Budgets → Create Budget** y crear una alerta de presupuesto en **1 €** (aviso por email al llegar al 50 % / 0,50 €). Mientras no crees recursos fuera del cupo Always Free, el gasto real seguirá siendo **0,00 €**.
- **Alternativa sin pasar a PAYG:** probar otro *Availability Domain* (AD-1 / AD-2 / AD-3), usar 2 OCPU / 12 GB RAM, o empezar con una instancia **`VM.Standard.E2.1.Micro`** (x86_64, 1 GB RAM, Always Free) mientras se libera capacidad ARM.

---

## 5. Paso 2.4 — Abrir puertos 80 y 443 en la VCN de Oracle

Para que Caddy pueda emitir certificados HTTPS automáticos (Let's Encrypt) y servir tus futuras webapps:

1. Dentro de la ficha de tu instancia creada, haz clic en la **Subnet** (en *Primary VNIC*).
2. Haz clic en la **Default Security List**.
3. Pulsa **Add Ingress Rules** y añade estas dos reglas:
   - **HTTP:** Source CIDR `0.0.0.0/0`, IP Protocol `TCP`, Destination Port Range `80`.
   - **HTTPS:** Source CIDR `0.0.0.0/0`, IP Protocol `TCP`, Destination Port Range `443`.
   - *(El puerto `22` ya viene abierto por defecto; en la Fase 3 lo cerraremos al público si decides entrar exclusivamente por Tailscale.)*

---

## 6. Paso 2.5 — Verificación inicial de conexión (T3 Code lo ejecuta)

Pide al usuario que te pase la **IP Pública IPv4** de la instancia recién creada y ejecuta:

```bash
ssh -i ~/.ssh/ssh-key-oracle.key -o StrictHostKeyChecking=accept-new ubuntu@<IP_PUBLICA_ORACLE> "uname -a && nproc && free -h && df -h /"
```

### Criterio de salida de Fase 2
- [ ] El comando devuelve `aarch64` (Ubuntu 24.04), los cores/RAM esperados y disco disponible.
- [ ] Puertos `80` y `443` añadidos en la Security List de la VCN.
- [ ] Listo para pasar a [`FASE_3_RED_SEGURA_Y_STACK_BASE.md`](FASE_3_RED_SEGURA_Y_STACK_BASE.md), donde T3 Code configurará todo el servidor automáticamente.
