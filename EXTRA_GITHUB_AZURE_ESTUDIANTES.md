# Extra — GitHub Student Developer Pack + Microsoft Azure for Students ($100/año gratis)

> **Ejecutada en dos tiempos (solicitud temprana → configuración tras aprobación).**
> **Objetivo de esta capa:** si tienes acceso a correo universitario/estudiantil (o justificante de matrícula), desbloquear **GitHub Pro / Student Developer Pack** y **Microsoft Azure for Students** (**$100 USD/año de crédito gratis sin tarjeta**, renovable cada año) y dejarlo registrado tanto en **T3 Code** como en tu **servidor Oracle** para que ambos sepan cuándo y para qué usarlo.

---

## 0. Por qué hacerlo en dos momentos distintos

La verificación de estudiante en GitHub **no es instantánea**: suele tardar entre **2 y 7 días** desde que envías la solicitud hasta que se activan las ventajas del *Student Developer Pack* (y con ellas el acceso directo a Azure for Students).

Por eso esta guía se divide en **3 bloques**:
1. **Día 0 (ahora mismo, ~5 min):** enviar la solicitud de GitHub Education y apuntarla como pendiente en `ESTADO.md` para no olvidarla.
2. **Día +2 a +7 (cuando llegue el email de aprobación):** activar **Azure for Students**, instalar `az` CLI en tu PC y configurar los servicios útiles.
3. **Registro de capacidades (T3 Code + Servidor Oracle):** actualizar `AGENTS.md` y el entorno de Oracle para que tu IA y tus apps sepan exactamente qué funciones pueden delegar a Azure / GitHub Student Pack.

---

## 1. Parte 1 — Solicitar ahora el GitHub Student Developer Pack (Día 0)

> [!TIP]
> **Haz esto cuanto antes** (incluso el mismo día de la Fase 1 o Fase 2), para que los días de revisión corran mientras montas el resto de la infraestructura.

### Pasos manuales en el navegador (~5 minutos)
1. Asegúrate de tener activada la **autenticación en dos pasos (2FA)** en tu cuenta de GitHub y tu **nombre completo real** en el perfil de facturación (*GitHub → Settings → Billing and licensing → Payment information*, sin necesidad de añadir tarjeta).
2. Añade tu **correo institucional de estudiante** como correo secundario verificado en *GitHub → Settings → Emails* (tu cuenta principal puede seguir siendo tu Gmail personal).
3. Entra en [**`https://education.github.com/pack`**](https://education.github.com/pack) y pulsa **Sign up for Student Developer Pack** (o entra directo en `https://github.com/settings/education/benefits`).
4. Selecciona tu centro educativo, confirma tu correo estudiantil y sube una prueba válida si te la pide (carné de estudiante con fecha vigente, resguardo de matrícula o certificado de estudios; haz la foto clara y con buena luz).
5. Envía la solicitud y espera el correo de confirmación de GitHub (**habitualmente 2–7 días**).

### Prompt para que T3 Code registre la espera y te avise
Copia y pega esto en tu proyecto `infraestructura-local` nada más enviar la solicitud:

```text
Acabo de solicitar el GitHub Student Developer Pack (fecha de hoy).
1. Anótalo en `ESTADO.md` como pendiente con la fecha de solicitud y la referencia a `docs/guia/EXTRA_GITHUB_AZURE_ESTUDIANTES.md` (Parte 2).
2. Cuando te avise de que GitHub me ha aprobado el pack (en 2-7 días), ejecutaremos juntos la Parte 2 y Parte 3 de esa guía para activar Azure for Students y registrar sus capacidades en T3 Code y en el servidor Oracle.
```

*(Opcional en T3 Code: también puedes pedirle que cree un recordatorio programado a 4 días vista para comprobar si ya llegó la aprobación en `https://github.com/settings/education/benefits`.)*

---

## 2. Parte 2 — Configuración tras la aprobación (Día +2 a +7)

En cuanto recibas el correo de GitHub confirmando que tu **Student Developer Pack** está activo (o si ya pudiste activar **Azure for Students** directamente con tu correo universitario), abre un hilo nuevo en `infraestructura-local` y pega este prompt:

```text
Ya tengo activo el GitHub Student Developer Pack y/o Azure for Students.
Lee `docs/guia/EXTRA_GITHUB_AZURE_ESTUDIANTES.md` (Partes 2 y 3) y guíame paso a paso adaptándote a mi entorno (T3 en PC local o en servidor remoto) y a las políticas de mi universidad:
1. Confirma conmigo si Azure for Students ($100/año sin tarjeta) ya está activo y qué servicios quiero habilitar ahora (por defecto los 3 de capa gratis F0: Speech, Document Intelligence y Translator; pregúntame si quiero backups en Blob Storage ahora o dejarlos para más adelante).
2. Intenta primero la vía más directa para operar Azure según mi entorno (`az login` local, `az login --use-device-code` en servidor remoto, o si mi universidad bloquea `az login`, improvisa automáticamente con Azure Cloud Shell `>_` o el navegador integrado/Preview de T3).
3. Detecta automáticamente qué regiones permite la política de mi suscripción Azure for Students antes de crear recursos (no asumas `westeurope` si está bloqueada) y elige la región permitida más cercana a mí.
4. Crea los recursos F0 elegidos, verifícalos con una llamada HTTP real (`HTTP 200`), guarda las claves de forma segura fuera de Git y configura la alerta de presupuesto ($50 / $80) apuntando a mi correo personal habitual (pregúntame cuál usar).
5. Registra en `AGENTS.md` y `ESTADO.md` de `infraestructura-local` y `servidor-oracle` tanto los servicios activos como un inventario compacto de los beneficios del GitHub Student Pack disponibles bajo demanda para futuros proyectos.
```

### 2.1 Activar Microsoft Azure for Students ($100 USD/año sin tarjeta)
Existen **dos vías equivalentes** (ambas activan la misma suscripción **`Azure for Students`** con **$100 USD** por 12 meses sin tarjeta):
1. **Directamente con tu correo universitario:** entra en [**`https://azure.microsoft.com/free/students/`**](https://azure.microsoft.com/free/students/), pulsa **Start free / Activate now** e inicia sesión con tu **correo institucional de estudiante**. Muchas universidades tienen convenio directo con Microsoft y validan el crédito al instante, sin necesidad de pasar antes por GitHub.
2. **A través del GitHub Student Developer Pack:** si tu universidad no valida directo por correo, entra desde la oferta de **Microsoft Azure** dentro de [`https://education.github.com/pack`](https://education.github.com/pack) usando tu cuenta vinculada de GitHub.
3. Al entrar al **Azure Portal** (`https://portal.azure.com`), verifica en **Cost Management + Billing → Subscriptions** que aparece tu suscripción **`Azure for Students`** con **$100 USD** disponibles.

> [!NOTE]
> **Protección de gasto y correo de alertas:** *Azure for Students* incluye por defecto un **límite de gasto (Spending Limit)** que pausa los servicios al agotar los $100 USD sin cobrarte nada. Aun así, crea una alerta en **Cost Management → Budgets** al **50 % ($50)** y **80 % ($80)** y pon como destinatario tu **correo personal habitual** (p. ej. tu Gmail), no solo el de la universidad, ya que es mucho más probable que lo leas a diario.

### 2.2 Cómo operar Azure según tu entorno y las políticas de tu universidad (Plan A, B y C)

Cada universidad configura distintas restricciones en su *tenant* de Microsoft Entra ID, y no todo el mundo ejecuta T3 Code en el mismo entorno. **T3 Code debe elegir la vía más fluida y cambiar de plan automáticamente si encuentra un bloqueo:**

#### Plan A — Azure CLI (`az`) desde terminal *(la vía más rápida si tu universidad lo permite)*
Instalar `az` CLI:
- **macOS:** `brew update && brew install azure-cli`
- **Windows (PowerShell):** `winget install --exact --id Microsoft.AzureCLI`
- **Linux (Debian/Ubuntu):** `curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash`

Autenticar según dónde corra tu T3 Code:
- **Si usas T3 Code en tu Mac/PC local** (con navegador en la misma máquina):
  ```bash
  az login
  az account show --output table
  ```
- **Si usas T3 Code en un servidor Linux remoto / headless** (sin navegador local en el servidor):
  ```bash
  az login --use-device-code
  az account show --output table
  ```
  *(T3 te mostrará la URL `https://login.microsoft.com/device` y un código temporal para aprobar desde tu navegador.)*

#### Plan B — Si tu universidad bloquea `az login` (error `AADSTS50105` o similar)
Es muy común que el departamento IT de una universidad bloquee el acceso de alumnos a la app *"Microsoft Azure CLI"*. **Esto NO afecta a tus recursos ni a las API keys**: las claves HTTP de Speech, OCR o Translator funcionan desde cualquier PC o servidor sin pasar por el login universitario.

Cuando ocurra esto, T3 Code debe improvisar sin atascarse usando una de estas dos alternativas:
1. **Vía B1 — Navegador integrado de T3 (`Preview`) + Azure Cloud Shell (`>_`) *(mínimo esfuerzo manual)*:**
   - T3 abre `https://portal.azure.com` en el panel de navegador compartido de T3.
   - Tú solo inicias sesión **una vez** con tu correo universitario y avisas a T3.
   - A partir de ahí, T3 puede abrir **Azure Cloud Shell (`>_`)** dentro de esa misma pestaña (o usar la interfaz web) para crear los recursos, configurar el presupuesto y recoger las claves automáticamente, cerrando la pestaña al terminar.
   - *(En T3 local también es igual de cómodo o incluso más rápido hacerlo desde el navegador local del usuario con la Vía B2.)*
2. **Vía B2 — Azure Cloud Shell (`>_`) en tu propio navegador *(~30 segundos)*:**
   - En `https://portal.azure.com`, pulsa el icono **`>_`** arriba a la derecha.
   - Si es la primera vez, elige **Bash → No storage account required** (*No se requiere cuenta de almacenamiento*) → suscripción **Azure for Students** → **Aplicar**.
   - Pega el bloque de comandos que te prepare T3 y pásale las claves resultantes mediante una entrada privada/archivo `.env` (nunca en texto plano si compartes logs).

#### Plan C — Si tu universidad también bloquea Cloud Shell
Crea los recursos directamente desde la interfaz gráfica de `https://portal.azure.com` (guiado paso a paso por T3 o a través del navegador compartido de T3) y copia *Endpoint* y *Key 1* desde el menú **Keys and Endpoint** de cada recurso.

### 2.3 Tropiezo frecuente: regiones restringidas en Azure for Students + creación en capa gratis `F0`

> [!IMPORTANT]
> **Política regional de Azure for Students:** muchas cuentas de estudiante tienen una *Azure Policy* que bloquea regiones populares (como `westeurope` o `eastus`) y solo autoriza un subconjunto reducido de regiones (por ejemplo 5 regiones concretas que varían por suscripción/país).
> **Regla para T3 Code:** antes de crear recursos, comprobar las regiones permitidas (inspeccionando `az policy assignment list` o leyendo la lista de ubicaciones permitidas si la creación devuelve error de política) y elegir la región permitida más cercana geográficamente al usuario. **La región solo determina el centro de datos (latencia), no el idioma** de las voces, OCR o traducción.

Bloque de referencia adaptable para crear los **3 servicios cognitivos en capa `F0` (0 $/mes)** desde `az` CLI o **Azure Cloud Shell** *(sustituyendo `<REGION_PERMITIDA>` y `<sufijo-unico>` por valores válidos)*:

```bash
set -e
RG="rg-ai-free"
LOC="<REGION_PERMITIDA>"      # Ej.: detectar primero con az policy assignment list
SUFIJO="<sufijo-unico>"       # Minúsculas/números, único globalmente en Azure

az provider register --namespace Microsoft.CognitiveServices --wait
az group create -n "$RG" -l "$LOC" -o none

az cognitiveservices account create -n "speech-${SUFIJO}-f0" -g "$RG" --kind SpeechServices --sku F0 -l "$LOC" --yes -o none
az cognitiveservices account create -n "docintel-${SUFIJO}-f0" -g "$RG" --kind FormRecognizer --sku F0 -l "$LOC" --yes -o none
az cognitiveservices account create -n "translator-${SUFIJO}-f0" -g "$RG" --kind TextTranslation --sku F0 -l "$LOC" --yes -o none
```

- **Coste garantizado 0 $ en capa `F0`:** los planes `F0` nunca descuentan de tus $100 USD; si algún mes superas el cupo gratuito, simplemente devuelven `HTTP 429` sin cobrarte.
- **Verificación obligatoria:** tras guardar las claves, T3 Code debe hacer una prueba HTTP real a cada servicio activado (p. ej. listar voces en Speech, consultar info en Document Intelligence y traducir `"Hola mundo"` en Translator) y confirmar `HTTP 200`.

### 2.4 Guardar credenciales de forma segura (PC + Servidor Oracle)
Igual que con `GEMINI_API_KEY`, **nunca guardes claves ni secretos de Azure dentro de Git**.

- **En tu Mac/PC (`~/.config/mi-infra/.env.shared`, `chmod 600`):** añade solo las variables de los servicios que actives:
  ```dotenv
  # Azure for Students (activar solo las que uses)
  AZURE_SUBSCRIPTION_ID=...
  AZURE_SPEECH_KEY=...
  AZURE_SPEECH_REGION=<REGION_PERMITIDA>
  AZURE_DOCUMENT_INTELLIGENCE_ENDPOINT=https://<recurso>.cognitiveservices.azure.com/
  AZURE_DOCUMENT_INTELLIGENCE_KEY=...
  AZURE_TRANSLATOR_KEY=...
  AZURE_TRANSLATOR_REGION=<REGION_PERMITIDA>
  AZURE_OPENAI_ENDPOINT=https://<recurso>.openai.azure.com/
  AZURE_OPENAI_KEY=...
  AZURE_STORAGE_CONNECTION_STRING=...
  ```
- **En el servidor Oracle:**
  - Para servicios compartidos por varias apps/bots en Oracle, T3 Code puede mantener un archivo privado `/home/<usuario>/apps/.env.azure` (`chmod 600`, fuera de Git) o inyectar únicamente las variables necesarias en el `.env` de cada app (`/home/<usuario>/apps/<app>/.env`, `chmod 600`).
  - **Principio de mínimo privilegio:** cada app en Oracle recibe solo la clave del servicio concreto de Azure que necesita (no la suscripción completa ni credenciales de administrador).

> [!TIP]
> **¿Se puede ver el saldo de Azure en `Usage → Limits` de T3 Code?**
> Las API keys de Speech/OCR/Translator (`F0`) no tienen permisos para consultar el saldo de $100. Leer costes desde un puente HTTP local requiere un *Service Principal* con rol `Cost Management Reader`, algo que muchas universidades bloquean en su *tenant*. Si tu universidad lo permite, T3 puede comprobarlo y montarlo; si está bloqueado, el *Spending Limit* + la alerta de presupuesto a tu correo personal son suficientes.

### 2.5 Qué servicios conviene activar (y qué evitar para no quemar los $100)

| Función | Servicio de Azure / GitHub Pack | Cuándo merece la pena usarlo | Coste estimado sobre los $100 |
| :--- | :--- | :--- | :--- |
| **Voz realista (TTS/STT)** | **Azure AI Speech** (capa F0 gratis + pago por uso) | Bots de voz, lectura natural de textos en español, transcripción rápida sin levantar Colab. | **0 $** en capa F0 (500k caracteres TTS + 5h STT/mes). |
| **OCR y extracción de PDFs/facturas** | **Azure AI Document Intelligence** (capa F0 gratis) | Extraer tablas, facturas y formularios complejos en apps/bots de Oracle. | **0 $** en capa F0 (500 páginas/mes). |
| **Traducción automática** | **Azure AI Translator** (capa F0 gratis) | Traducción masiva de documentos o mensajes en bots. | **0 $** en capa F0 (2M caracteres/mes). |
| **Backups en la nube para Oracle** *(opcional)* | **Azure Blob Storage (Cool/Hot)** + `rclone` | Guardar copias nocturnas cifradas de `~/apps/` y SQLite desde tu servidor Oracle (puedes dejarlo pendiente si ya usas Drive/OneDrive). | **~0,02–0,10 $/mes** (prácticamente gratis para unos pocos GB). |
| **Computación x86_64 puntual** | **Azure Container Instances / VM B-series / Functions** | Ejecutar una imagen Docker o binario que **solo exista para `x86_64`** (cuando Oracle ARM64 no sirve) o una prueba en otra IP/región. | Bajo demanda (**apagar/eliminar al terminar** para no drenar crédito). |
| **Modelos de IA adicionales** | **GitHub Models / Azure AI Foundry** | Respaldo cuando se agote cuota de Gemini o para probar modelos de OpenAI/Meta/Mistral vía API desde scripts y bots. | GitHub Models tiene capa gratuita con `GITHUB_TOKEN`; Azure consume crédito según uso. |
| **Dominio propio 1 año** | **Namecheap `.me` / Name.com** (GitHub Student Pack) | Sustituir `miservidor.duckdns.org` por un dominio propio (`tudominio.me`) apuntando a Oracle + Caddy HTTPS. | **0 $** el primer año (recuerda desactivar auto-renovación si no quieres pagarlo el año 2). |
| **Otros beneficios bajo demanda** | **GitHub Student Developer Pack** | GitHub Pro, Copilot en editores (VS Code/JetBrains), créditos de DigitalOcean/MongoDB Atlas, Sentry, Figma/Canva Pro, Termius Pro… *(No son agentes dentro de T3 Code, pero son muy útiles como recursos externos bajo demanda.)* | **0 $** mientras dure el estado de estudiante. |

> [!WARNING]
> **Qué NO dejar encendido 24/7 en Azure for Students:** nunca dejes una VM grande, una base de datos SQL gestionada ni un clúster AKS corriendo 24/7 sin vigilarlo; para servicios 24/7 ya tienes **Oracle Cloud Always Free (4 OCPU / 24 GB RAM a 0 €)**, que no consume tus $100 de Azure. Usa Azure como **caja de herramientas especializada y backups**, no para duplicar Oracle.

---

## 3. Parte 3 — Cómo hacer que T3 Code y el Servidor Oracle sepan que pueden usarlo

Para que **T3 Code** proponga y utilice Azure / GitHub Student Pack de forma inteligente (sin que tengas que recordárselo en cada hilo), y para que el **servidor Oracle** pueda consumir sus servicios desde bots, webapps y backups, realiza estos **3 ajustes ligeros**:

### 3.1 En `infraestructura-local/AGENTS.md` (conocimiento global de tu PC y T3 Code)
Añade este bloque compacto (pocas líneas, casi 0 tokens) en la sección de entorno de `infraestructura-local/AGENTS.md`:

```markdown
- **Recursos cloud activos (orden de prioridad):**
  1. **Oracle Cloud Always Free** (`ssh oracle`, ARM64 4 OCPU / 24 GB RAM): webapps, bots y servicios 24/7.
  2. **Gemini API Pro ($10/mes)** y **Colab GPU (~200 CU/mes)**: IA general por lotes y jobs con GPU (T4/L4/A100).
  3. **Azure for Students ($100/año, región `<REGION_PERMITIDA>`):** servicios cognitivos capa gratis `F0` activos (Speech TTS/STT, Document Intelligence OCR, Translator); opcionalmente Blob Storage backups y cómputo puntual `x86_64` (apagar al terminar). Nunca dejar VMs 24/7 encendidas en Azure.
  4. **GitHub Student Pack (disponible bajo demanda en `education.github.com/pack`):** GitHub Pro/Models (`GITHUB_TOKEN`), dominios gratis 1 año, créditos puntuales (DigitalOcean, MongoDB Atlas), Sentry, JetBrains, Figma/Canva Pro, Termius Pro. Proponer cuando encajen en un proyecto nuevo.
  5. Credenciales compartidas en `~/.config/mi-infra/.env.shared` (`chmod 600`, nunca en Git).
```

### 3.2 En `servidor-oracle/AGENTS.md` (para que tus apps y bots de Oracle sepan usarlo)
Añade estas líneas en `servidor-oracle/AGENTS.md`:

```markdown
- **Integraciones disponibles desde Oracle:**
  - **Gemini API:** para IA general en bots y webapps (clave en `/home/<usuario>/apps/<app>/.env`).
  - **Azure for Students (región `<REGION_PERMITIDA>`):** disponible para offload desde apps de Oracle cuando necesiten **OCR/PDFs** (Document Intelligence `F0`), **voz TTS/STT** (Azure Speech `F0`), **traducción** (`F0`), **backups remotos** (`rclone` hacia Azure Blob Storage) o **contenedores `x86_64` puntuales** que no corran en ARM64.
  - **GitHub Student Pack (bajo demanda):** GitHub Models (API respaldo con `GITHUB_TOKEN`) y dominio propio gratis 1 año (apuntando a Caddy HTTPS) si un proyecto necesita salir de DuckDNS.
  - **Seguridad:** inyectar en el `.env` de cada app (`chmod 600`) solo las claves de Azure que esa app concreta utilice.
```

### 3.3 En el servidor Oracle (opcional: backups a Azure Blob Storage con `rclone`)
Si decides activar una **Storage Account** en Azure (con un contenedor privado `oracle-backups`), T3 Code puede configurar el remoto en Oracle sin dejar la clave en el historial de comandos (`rclone config` interactivo):
```bash
# Opción recomendada (sin exponer la clave en ~/.bash_history):
ssh -t oracle "rclone config"
# Elegir: n (New remote) -> nombre: azure-backups -> tipo: azureblob -> introducir account y key

# Verificar acceso al contenedor:
ssh oracle "rclone lsd azure-backups:"
```
A partir de ese momento, el script de backups nocturnos de Fase 3 puede subir los snapshots cifrados de `~/apps/` directamente a `azure-backups:oracle-backups/` por céntimos al mes de tus $100 gratis.

---

## 4. Criterio de salida (Checklist)

### Al terminar la Parte 1 (Día 0)
- [ ] Solicitud de **GitHub Student Developer Pack** enviada en `education.github.com/pack`.
- [ ] Registrado en `ESTADO.md` con fecha de solicitud para hacer seguimiento a los 2–7 días.

### Al terminar las Partes 2 y 3 (Tras aprobación)
- [ ] **GitHub Student Developer Pack** aprobado y/o **Azure for Students ($100/año)** activo en `portal.azure.com`.
- [ ] Alerta de presupuesto configurada en Azure Cost Management ($50 / $80) apuntando a tu **correo personal habitual**.
- [ ] Región permitida detectada y servicios elegidos (`F0`) creados (vía `az` CLI, Cloud Shell o navegador) y verificados con respuesta real (`HTTP 200`).
- [ ] Claves guardadas solo en `~/.config/mi-infra/.env.shared` (PC) y/o `.env` de cada app en Oracle (`chmod 600`), nunca en Git.
- [ ] Servicios activos e inventario de beneficios bajo demanda documentados en `infraestructura-local/AGENTS.md`, `servidor-oracle/AGENTS.md` y `ESTADO.md` (con commit + push en GitHub).
