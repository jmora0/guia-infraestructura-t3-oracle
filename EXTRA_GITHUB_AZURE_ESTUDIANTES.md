# Extra — GitHub Student Developer Pack + Microsoft Azure for Students ($100/año)

*Última verificación: diciembre de 2026 · T3 Code v0.1.17*

> **Ejecutada en dos tiempos (solicitud temprana → configuración tras aprobación).**
> **Objetivo de esta capa:** aprovechar beneficios de estudiante verificados —**GitHub Student Developer Pack** y **Microsoft Azure for Students** (**$100 USD por 12 meses sin tarjeta**, sujeto a renovación)— y dejar registrado en `AGENTS.md` y Oracle únicamente lo que actives y compruebes.

---

## 0. Elegibilidad y flujo en dos tiempos

> [!IMPORTANT]
> **Elegibilidad independiente:** **GitHub Education** y **Microsoft Azure for Students** tienen requisitos propios. Azure for Students exige, entre otros criterios, tener **≥ 18 años** y estar matriculado en **estudios superiores acreditados a tiempo completo** (la aprobación en GitHub no garantiza automáticamente la elegibilidad en Azure).

Esta guía se divide en 3 bloques:
1. **Día 0 (~5 min):** enviar la solicitud de GitHub Education (suele tardar **2–7 días**) y anotarla en `ESTADO.md`.
2. **Tras la aprobación:** activar Azure for Students (si cumples requisitos), elegir qué servicios habilitar y verificarlos por una vía autorizada por tu institución.
3. **Registro en `AGENTS.md` y Oracle:** documentar solo los servicios activos, región, límites y fecha de renovación.

---

## 1. Parte 1 — Solicitar el GitHub Student Developer Pack (Día 0)

1. Activa la **autenticación en dos pasos (2FA)** en GitHub y completa tu nombre real en *Settings → Billing and licensing → Payment information* (sin añadir tarjeta).
2. Añade tu **correo institucional** como correo secundario verificado en *Settings → Emails*.
3. Entra en [**`https://education.github.com/pack`**](https://education.github.com/pack) (o `https://github.com/settings/education/benefits`), selecciona tu centro educativo, confirma tu correo y sube un comprobante vigente si te lo pide.
4. Envía la solicitud y espera la confirmación (normalmente **2–7 días**).

Prompt para anotar la espera en `infraestructura-local`:
```text
Acabo de solicitar el GitHub Student Developer Pack (fecha de hoy).
Anótalo en `ESTADO.md` como pendiente con la fecha y referencia a `../guia-infraestructura-t3-oracle/EXTRA_GITHUB_AZURE_ESTUDIANTES.md` (Parte 2).
```

---

## 2. Parte 2 — Activación y configuración tras la aprobación

Cuando tengas aprobado el pack y/o activo Azure for Students, abre un hilo nuevo en `infraestructura-local`:

```text
Ya tengo activo el GitHub Student Developer Pack y/o Azure for Students.
Lee `../guia-infraestructura-t3-oracle/EXTRA_GITHUB_AZURE_ESTUDIANTES.md` (Partes 2 y 3) y guíame paso a paso:
1. Pregúntame qué servicios concretos quiero habilitar (no crees ninguno sin mi confirmación; por ejemplo Speech, Document Intelligence o Translator en capa F0, y/o Blob Storage Hot para backups).
2. Usa únicamente vías de acceso autorizadas por la política de mi institución (`az login`, `az login --use-device-code`, Azure Cloud Shell `>_` o Portal web). No intentes eludir bloqueos institucionales ni recojas claves desde un navegador compartido.
3. Antes de crear recursos, verifica la suscripción activa, la política regional efectiva, la cuota F0 disponible y los recursos ya existentes.
4. Crea solo los recursos elegidos, pruébalos con una llamada HTTP real y ayúdame a guardar las claves por canal privado fuera de Git.
5. Si algún menú, comando, cuota o servicio cambió, o no dispongo de alguno de ellos, adáptate con una alternativa equivalente y autorizada (sin secretos en claro y consultándome antes si puede implicar coste).
6. Registra en `AGENTS.md` y `ESTADO.md` únicamente lo activado y verificado, con su región y fecha de renovación.
```

### 2.1 Activar Microsoft Azure for Students ($100 USD / 12 meses)
Existen dos vías equivalentes (si cumples requisitos de Microsoft):
1. **Directamente con tu correo universitario:** [`https://azure.microsoft.com/free/students/`](https://azure.microsoft.com/free/students/).
2. **Desde GitHub Student Developer Pack:** enlace de Microsoft Azure dentro de `https://education.github.com/pack`.

Verifica en **Azure Portal** (`https://portal.azure.com`) → **Cost Management + Billing → Subscriptions** que aparece **`Azure for Students`** con crédito disponible y fecha de caducidad/renovación.

> [!NOTE]
> **Control de gasto:** Azure for Students incluye un *Spending Limit* que pausa servicios al agotar el crédito. Aun así, crea una alerta en **Cost Management → Budgets** (p. ej. al **50 %** y **80 %**) enviándola a tu **correo personal habitual**, además del institucional.

### 2.2 Vías autorizadas para operar Azure

#### Opción A — Azure CLI (`az`) si tu institución lo permite
- **macOS:** `brew update && brew install azure-cli`
- **Windows (PowerShell):** `winget install --exact --id Microsoft.AzureCLI`
- **Linux (Debian/Ubuntu):** `curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash`

Inicio de sesión:
- En PC local con navegador: `az login && az account show --output table`
- En entorno remoto/headless: `az login --use-device-code && az account show --output table`

#### Opción B — Si tu institución restringe `az login` (`AADSTS50105` o similar)
Muchas instituciones bloquean el acceso de alumnos a la app *"Microsoft Azure CLI"*. En ese caso, utiliza únicamente alternativas **autorizadas por tu institución**:
1. **Azure Cloud Shell (`>_`)** en tu propio navegador dentro de `https://portal.azure.com` (elige *Bash → No storage account required* si es la primera vez).
2. **Interfaz gráfica de Azure Portal** en tu sesión personal (evita recoger API keys en sesiones de navegador compartidas).

*(Si una política institucional también restringe las API keys o ciertos servicios, respétala y no intentes esquivarla.)*

### 2.3 Política regional y creación selectiva en capa `F0`

> [!IMPORTANT]
> **Regiones y residencia de datos:** muchas suscripciones de estudiante aplican una *Azure Policy* que restringe las regiones permitidas. Antes de crear recursos, consulta la política activa (`az policy assignment list`), la disponibilidad real de cada servicio y la cuota `F0`. Recuerda que la región influye en **latencia, funcionalidades disponibles y residencia de datos**, no solo en el centro de datos.

Bloque de referencia (**sintaxis Bash / Azure Cloud Shell / WSL**; sustituye `<REGION_PERMITIDA>` y `<sufijo-unico>` y deja solo las líneas de los servicios que hayas elegido):

```bash
set -euo pipefail
RG="rg-ai-free"
LOC="<REGION_PERMITIDA>"
SUFIJO="<sufijo-unico>"

# 1. Revisar suscripción y recursos existentes antes de crear nada
az account show --query "{name:name,id:id,state:state}" -o table
az policy assignment list --query "[].{name:name,params:parameters}" -o jsonc
az resource list --query "[].{name:name,type:type,location:location}" -o table

# 2. Registrar proveedor y crear grupo de recursos
az provider register --namespace Microsoft.CognitiveServices --wait
az group create -n "$RG" -l "$LOC" -o none

# 3. Crear solo los servicios elegidos (capa F0)
az cognitiveservices account create -n "speech-${SUFIJO}-f0" -g "$RG" --kind SpeechServices --sku F0 -l "$LOC" --yes -o none
az cognitiveservices account create -n "docintel-${SUFIJO}-f0" -g "$RG" --kind FormRecognizer --sku F0 -l "$LOC" --yes -o none
az cognitiveservices account create -n "translator-${SUFIJO}-f0" -g "$RG" --kind TextTranslation --sku F0 -l "$LOC" --yes -o none
```

- **Verifica siempre la cuota y respuesta real:** aunque la capa `F0` suele tener cupo gratuito y limitar exceso con `HTTP 429` o error de cuota, comprueba las condiciones vigentes de cada servicio en tu suscripción y valida cada recurso con una llamada HTTP real.

### 2.4 Guardar credenciales de forma segura (PC + Oracle)
Nunca guardes claves en Git ni las pegues en claro en el chat:
- **PC local (`~/.config/mi-infra/.env.shared`, `chmod 600`):** añade solo las variables de los servicios que realmente actives:
  ```dotenv
  AZURE_SPEECH_KEY=...
  AZURE_SPEECH_REGION=<REGION_PERMITIDA>
  AZURE_DOCUMENT_INTELLIGENCE_ENDPOINT=https://<recurso>.cognitiveservices.azure.com/
  AZURE_DOCUMENT_INTELLIGENCE_KEY=...
  AZURE_TRANSLATOR_KEY=...
  AZURE_TRANSLATOR_REGION=<REGION_PERMITIDA>
  ```
- **Oracle (mínimo privilegio):** inyecta en `/home/<usuario>/apps/<app>/.env` (`chmod 600`) **únicamente** la clave del servicio que use esa aplicación.

### 2.5 Servicios útiles, límites reales y precauciones

| Función | Servicio | Uso y límites clave a conocer | Coste estimado sobre los $100 |
| :--- | :--- | :--- | :--- |
| **Voz (TTS/STT)** | **Azure AI Speech** (`F0`) | Bots de voz, locución y transcripción ligera. Verifica cuota mensual vigente en portal. | **0 $** dentro del cupo `F0`. |
| **OCR de PDFs/facturas** | **Document Intelligence** (`F0`) | **Límite `F0`:** hasta **2 páginas por documento** y **4 MB**; el análisis es **asíncrono** (enviar operación y consultar el resultado en un segundo paso). | **0 $** dentro del cupo `F0`. |
| **Traducción** | **Azure AI Translator** (`F0`) | Traducción de textos y mensajes en bots/scripts. | **0 $** dentro del cupo `F0`. |
| **Backups cifrados de Oracle** *(opcional)* | **Azure Blob Storage — tier `Hot`** | Para copias rotativas con retención corta (< 30 días), usa **tier `Hot`** (el tier **`Cool`** penaliza borrados antes de 30 días). Usa siempre `rclone crypt`. | Bajo (depende de GB y operaciones). |
| **Cómputo `x86_64` puntual** | **VM B-series / ACI** | Imágenes o binarios sin versión `ARM64`. **Al terminar, deja la VM en estado `Deallocated`** (no solo apagada desde el SO) y elimina discos/IPs residuales facturables. | Consume crédito mientras esté asignada/activa. |
| **Modelos de IA alternativos** | **Azure AI Foundry** | Acceso API a otros modelos cuando necesites un respaldo o pruebas concretas (revisa consumo en portal). | Según uso sobre los $100. |
| **Dominio propio 1 año** | **Namecheap `.me` / Name.com** (Student Pack) | Apuntar un dominio propio a tu Oracle + Caddy HTTPS (recuerda desactivar la auto-renovación si no deseas pagarlo el año 2). | **0 $** el primer año. |
| **Otros beneficios** | **GitHub Student Pack** | GitHub Pro, Copilot en editores, minutos de Actions, créditos de terceros (MongoDB Atlas, DigitalOcean…), Sentry, JetBrains, Figma/Canva Pro, Termius Pro. | Según condiciones de cada proveedor. |

> [!WARNING]
> **Qué NO dejar encendido 24/7 en Azure for Students:** no dupliques en Azure servicios 24/7 que ya corren en **Oracle Always Free** (VMs permanentes, bases SQL gestionadas o clústeres AKS consumirán rápidamente tus $100).

---

## 3. Parte 3 — Registrar capacidades en T3 Code y Oracle

Mantén una nota compacta (sin claves) en `AGENTS.md` de `infraestructura-local` y `servidor-oracle` con **solo los recursos realmente activos y su fecha de renovación**:

### 3.1 En `infraestructura-local/AGENTS.md`
```markdown
- **Azure for Students (activo hasta YYYY-MM-DD, región `<REGION_PERMITIDA>`):**
  - Servicios `F0` verificados: `[listar solo los activos, p. ej. Speech, Document Intelligence (máx. 2 pág./4 MB asíncrono), Translator]`.
  - Uso puntual `x86_64`: dejar VMs en `Deallocated` y limpiar discos/IPs al terminar.
  - Credenciales en `~/.config/mi-infra/.env.shared` (`chmod 600`, fuera de Git).
- **GitHub Student Pack (activo):** GitHub Pro, Copilot, Actions y beneficios bajo demanda en `education.github.com/pack`.
```

### 3.2 En `servidor-oracle/AGENTS.md`
```markdown
- **Integraciones Azure disponibles desde Oracle (región `<REGION_PERMITIDA>`):** listar solo servicios verificados (p. ej. Speech `F0`, OCR `F0`, Translator `F0`, backups cifrados en Blob Hot). Inyectar en el `.env` (`0600`) de cada app únicamente las claves que necesite.
```

### 3.3 Backups cifrados en Azure Blob Storage con `rclone` (opcional)
Si creaste una Storage Account (**tier `Hot`**) con contenedor privado `oracle-backups`:
1. Configura de forma interactiva el remoto base `azureblob` y encima un remoto cifrado **`backups-crypt`** (`type: crypt`) siguiendo [`EXTRA_BACKUPS_Y_RESTAURACION.md`](EXTRA_BACKUPS_Y_RESTAURACION.md):
   ```bash
   ssh -t oracle "rclone config"
   ```
2. **Valida escritura, lectura y borrado real** (no basta con `rclone lsd`, que solo lista contenedores):
   ```bash
   ssh oracle '
     echo "probe-azure" | rclone rcat backups-crypt:oracle/_probe.txt
     test "$(rclone cat backups-crypt:oracle/_probe.txt)" = "probe-azure"
     rclone deletefile backups-crypt:oracle/_probe.txt
     echo "OK: remoto cifrado en Azure Blob operativo."
   '
   ```
3. Conecta `~/scripts/backup.sh` y comprueba la restauración aislada con `~/scripts/restore.sh`.

---

## 4. Criterio de salida (Checklist)

### Parte 1 (Día 0)
- [ ] Solicitud de **GitHub Student Developer Pack** enviada y apuntada en `ESTADO.md`.

### Partes 2 y 3 (Tras aprobación)
- [ ] Elegibilidad de **Azure for Students** confirmada, alerta de presupuesto (50 % / 80 %) dirigida a tu correo personal y fecha de renovación anotada.
- [ ] Política regional, cuotas y recursos existentes comprobados antes de crear.
- [ ] Solo los servicios elegidos creados y verificados con respuesta HTTP real.
- [ ] Si activaste Blob Storage backups: tier `Hot` elegido, `rclone crypt` probado con escritura/lectura/borrado y restauración verificada.
- [ ] Claves guardadas fuera de Git (`chmod 600`) y estado real actualizado en `AGENTS.md` y `ESTADO.md`.
