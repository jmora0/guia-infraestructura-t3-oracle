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

En cuanto recibas el correo de GitHub confirmando que tu **Student Developer Pack** está activo, abre un hilo nuevo en `infraestructura-local` y pega este prompt:

```text
Ya me han aprobado el GitHub Student Developer Pack.
Lee `docs/guia/EXTRA_GITHUB_AZURE_ESTUDIANTES.md` (Partes 2 y 3) y guíame paso a paso para:
1. Activar Microsoft Azure for Students ($100/año sin tarjeta).
2. Instalar y autenticar Azure CLI (`az`) en mi PC y configurar alertas de control de crédito.
3. Dejar configurado el archivo seguro de credenciales y las integraciones que elija.
4. Registrar esta capacidad en el `AGENTS.md` y `ESTADO.md` de `infraestructura-local` y de `servidor-oracle` (y en el servidor Oracle si aplica) para que tanto tú (T3 Code) como mis apps en Oracle sepáis cuándo y cómo usar Azure y las ventajas de GitHub Student Pack.
```

### 2.1 Activar Microsoft Azure for Students ($100 USD/año sin tarjeta)
1. Entra en [**`https://azure.microsoft.com/free/students/`**](https://azure.microsoft.com/free/students/) (o haz clic en la oferta de **Microsoft Azure** dentro de tu portal de *GitHub Student Developer Pack*).
2. Pulsa **Start free / Activate now** e inicia sesión con tu cuenta de **Microsoft** (o inicia sesión con **GitHub** vinculado).
3. Completa la verificación académica (si ya tienes el GitHub Student Pack aprobado, suele validarse en segundos sin pedir tarjeta de crédito).
4. Al entrar al **Azure Portal** (`https://portal.azure.com`), verifica en **Cost Management + Billing → Subscriptions** que aparece tu suscripción **`Azure for Students`** con **$100 USD** de crédito disponible y validez de 12 meses.

> [!NOTE]
> **Protección de gasto integrada:** la suscripción *Azure for Students* incluye por defecto un **límite de gasto (Spending Limit)** que pausa los servicios al consumir los $100 USD sin cobrarte nada. Aun así, conviene crear una alerta en **Cost Management → Budgets** al **50 % ($50)** y **80 % ($80)** para evitar sorpresas.

### 2.2 Instalar y autenticar Azure CLI (`az`) en tu Mac/PC (T3 Code lo ejecuta)
- **macOS:**
  ```bash
  brew update && brew install azure-cli
  ```
- **Windows (PowerShell):**
  ```powershell
  winget install --exact --id Microsoft.AzureCLI
  ```
- **Linux (Debian/Ubuntu):**
  ```bash
  curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
  ```

Autenticar y verificar la suscripción activa:
```bash
az login
az account show --output table
```

### 2.3 Guardar credenciales de forma segura (PC + Servidor Oracle)
Igual que con `GEMINI_API_KEY`, **nunca guardes claves ni secretos de Azure dentro de Git**.

- **En tu Mac/PC (`~/.config/mi-infra/.env.shared`, `chmod 600`):** añade solo las variables de los servicios que actives:
  ```dotenv
  # Azure for Students (activar solo las que uses)
  AZURE_SUBSCRIPTION_ID=...
  AZURE_SPEECH_KEY=...
  AZURE_SPEECH_REGION=westeurope
  AZURE_DOCUMENT_INTELLIGENCE_ENDPOINT=https://<recurso>.cognitiveservices.azure.com/
  AZURE_DOCUMENT_INTELLIGENCE_KEY=...
  AZURE_TRANSLATOR_KEY=...
  AZURE_TRANSLATOR_REGION=westeurope
  AZURE_OPENAI_ENDPOINT=https://<recurso>.openai.azure.com/
  AZURE_OPENAI_KEY=...
  AZURE_STORAGE_CONNECTION_STRING=...
  ```
- **En el servidor Oracle:**
  - Para servicios compartidos por varias apps/bots en Oracle, T3 Code puede mantener un archivo privado `/home/<usuario>/apps/.env.azure` (`chmod 600`, fuera de Git) o inyectar únicamente las variables necesarias en el `.env` de cada app (`/home/<usuario>/apps/<app>/.env`, `chmod 600`).
  - **Principio de mínimo privilegio:** cada app en Oracle recibe solo la clave del servicio concreto de Azure que necesita (no la suscripción completa ni credenciales de administrador).

### 2.4 Qué servicios conviene activar (y qué evitar para no quemar los $100)

| Función | Servicio de Azure / GitHub Pack | Cuándo merece la pena usarlo | Coste estimado sobre los $100 |
| :--- | :--- | :--- | :--- |
| **Voz realista (TTS/STT)** | **Azure AI Speech** (capa F0 gratis + pago por uso) | Bots de voz, lectura natural de textos en español, transcripción rápida sin levantar Colab. | **0 $** en capa F0 (500k caracteres TTS + 5h STT/mes). |
| **OCR y extracción de PDFs/facturas** | **Azure AI Document Intelligence** (capa F0 gratis) | Extraer tablas, facturas y formularios complejos en apps/bots de Oracle. | **0 $** en capa F0 (500 páginas/mes). |
| **Traducción automática** | **Azure AI Translator** (capa F0 gratis) | Traducción masiva de documentos o mensajes en bots. | **0 $** en capa F0 (2M caracteres/mes). |
| **Backups en la nube para Oracle** | **Azure Blob Storage (Cool/Hot)** + `rclone` | Guardar copias nocturnas cifradas de `~/apps/` y SQLite desde tu servidor Oracle. | **~0,02–0,10 $/mes** (prácticamente gratis para unos pocos GB). |
| **Computación x86_64 puntual** | **Azure Container Instances / VM B-series / Functions** | Ejecutar una imagen Docker o binario que **solo exista para `x86_64`** (cuando Oracle ARM64 no sirve) o una prueba en otra IP/región. | Bajo demanda (**apagar/eliminar al terminar** para no drenar crédito). |
| **Modelos de IA adicionales** | **Azure AI Foundry / GitHub Models** | Respaldo cuando se agote cuota de Gemini o para probar modelos de OpenAI/Microsoft/Meta vía API. | GitHub Models tiene capa gratuita con `GITHUB_TOKEN`; Azure consume crédito según uso. |
| **Dominio propio 1 año** | **Namecheap `.me` / Name.com** (GitHub Student Pack) | Sustituir `miservidor.duckdns.org` por un dominio propio (`tudominio.me`) apuntando a Oracle + Caddy HTTPS. | **0 $** el primer año (recuerda desactivar auto-renovación si no quieres pagarlo el año 2). |
| **GitHub Pro + Copilot** | **GitHub Student Developer Pack** | Más minutos de GitHub Actions, páginas privadas, Copilot en IDE y herramientas del pack. | **0 $** mientras dure el estado de estudiante. |

> [!WARNING]
> **Qué NO dejar encendido 24/7 en Azure for Students:** nunca dejes una VM grande, una base de datos SQL gestionada ni un clúster AKS corriendo 24/7 sin vigilarlo; para servicios 24/7 ya tienes **Oracle Cloud Always Free (4 OCPU / 24 GB RAM a 0 €)**, que no consume tus $100 de Azure. Usa Azure como **caja de herramientas especializada y backups**, no para duplicar Oracle.

---

## 3. Parte 3 — Cómo hacer que T3 Code y el Servidor Oracle sepan que pueden usarlo

Para que **T3 Code** proponga y utilice Azure / GitHub Student Pack de forma inteligente (sin que tengas que recordárselo en cada hilo), y para que el **servidor Oracle** pueda consumir sus servicios desde bots, webapps y backups, realiza estos **3 ajustes ligeros**:

### 3.1 En `infraestructura-local/AGENTS.md` (conocimiento global de tu PC y T3 Code)
Añade este bloque compacto (solo 5 líneas, casi 0 tokens) en la sección de entorno de `infraestructura-local/AGENTS.md`:

```markdown
- **Recursos cloud activos (orden de prioridad):**
  1. **Oracle Cloud Always Free** (`ssh oracle`, ARM64 4 OCPU / 24 GB RAM): webapps, bots y servicios 24/7.
  2. **Gemini API Pro ($10/mes)** y **Colab GPU (~200 CU/mes)**: IA general por lotes y jobs con GPU (T4/L4/A100).
  3. **GitHub Student Pack + Azure for Students ($100/año, `az` CLI):** usar para servicios cognitivos de capa gratis/bajo coste (Speech TTS/STT, Document Intelligence OCR, Translator), backups en Azure Blob Storage, cómputo puntual `x86_64` (apagar al terminar), GitHub Actions/Models y dominio propio opcional. Nunca dejar VMs 24/7 encendidas en Azure.
  4. Credenciales compartidas en `~/.config/mi-infra/.env.shared` (`chmod 600`, nunca en Git).
```

### 3.2 En `servidor-oracle/AGENTS.md` (para que tus apps y bots de Oracle sepan usarlo)
Añade estas líneas en `servidor-oracle/AGENTS.md`:

```markdown
- **Integraciones disponibles desde Oracle:**
  - **Gemini API:** para IA general en bots y webapps (clave en `/home/<usuario>/apps/<app>/.env`).
  - **Azure for Students:** disponible para offload desde apps de Oracle cuando necesiten **OCR/PDFs** (Document Intelligence), **voz TTS/STT** (Azure Speech), **traducción**, **backups remotos** (`rclone` hacia Azure Blob Storage) o **contenedores `x86_64` puntuales** que no corran en ARM64.
  - **Seguridad:** inyectar en el `.env` de cada app (`chmod 600`) solo las claves de Azure que esa app concreta utilice.
```

### 3.3 En el servidor Oracle (opcional: backups a Azure Blob Storage con `rclone`)
Si activas una **Storage Account** en Azure (con un contenedor privado `oracle-backups`), T3 Code puede configurar el remoto en Oracle sin dejar la clave en el historial de comandos (`rclone config` interactivo o pasando la clave por `stdin` / `HISTCONTROL=ignorespace`):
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
- [ ] **GitHub Student Developer Pack** aprobado y **Azure for Students ($100/año)** activo en `portal.azure.com`.
- [ ] Alerta de presupuesto configurada en Azure Cost Management ($50 / $80).
- [ ] `az login` verificado en tu Mac/PC (`az account show`).
- [ ] Servicios elegidos creados y claves guardadas solo en `~/.config/mi-infra/.env.shared` (PC) y/o `.env` de cada app en Oracle (`chmod 600`).
- [ ] Capacidades documentadas en `infraestructura-local/AGENTS.md`, `servidor-oracle/AGENTS.md` y `ESTADO.md` (con commit + push en GitHub).
