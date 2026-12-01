# Fase 4 — Crédito API Pro ($10/mes), GPUs de Google Colab (200 CU/mes), GitHub y Modelo Low-Token

> **Ejecutada desde T3 Code.**
> **Objetivo de esta capa:** exprimir al 100 % los recursos incluidos en tu suscripción **Google AI Pro** (crédito mensual de **Gemini API** + **GPUs de Google Colab** desde terminal), automatizar **GitHub por hitos** y adoptar el **modelo de proyectos low-token**.

---

## 0. Qué motor usar para cada trabajo (Mapa de decisión)

Con esta infraestructura tienes **4 motores complementarios** (y un **5º motor opcional** si eres estudiante) y saber cuándo usar cada uno es lo que más cuota y tiempo ahorra:

| Recurso | Coste | Para qué usarlo | Para qué NO usarlo |
| :--- | :--- | :--- | :--- |
| **T3 Code + Antigravity (Chat)** | Incluido en Google AI Pro | Programar, diseñar, depurar, administrar Oracle, orquestar scripts y subagentes. | Procesar 200 fotos/documentos uno a uno dentro del chat (quema cuota). |
| **Gemini API ($10/mes gratis)** | Incluido en Google AI Pro | Bots 24/7 en Oracle (Telegram/WhatsApp), scripts de cribado masivo, resúmenes por lotes. | Chat interactivo de programación (para eso ya tienes T3 Code). |
| **Oracle Cloud Always Free** | 0 €/mes (4 OCPU ARM, 24 GB RAM) | Webapps 24/7, bots, bases de datos, Caddy HTTPS, automatizaciones ligeras. | Render pesado de IA/vídeo o modelos que requieren GPU dedicada. |
| **Google Colab GPU (~200 CU/mes)** | Incluido en Google AI Pro | Tareas pesadas puntuales con GPU (**T4, L4, A100**): transcripción Whisper, separación de audio (Demucs), fine-tuning, visión/ML pesado. | Servicios 24/7 (las sesiones consumen Compute Units por hora y se apagan al terminar). |
| **GitHub Student + Azure for Students** *(opcional)* | 0 €/año ($100 crédito/año sin tarjeta) | Voz TTS/STT (Azure Speech), OCR de PDFs/facturas (Document Intelligence), traducción, backups de Oracle en Azure Blob Storage, cómputo puntual `x86_64`, GitHub Models y dominio gratis 1 año. | Servicios 24/7 pesados (para 24/7 usa Oracle Always Free y no gastes el crédito de Azure). |

---

## 1. Crédito Mensual Gratuito de API ($10 USD/mes) para Cuentas Google AI Pro

Una suscripción activa de **Google AI Pro** incluye **$10 USD/mes** en créditos promocionales de Google Cloud / Google Developer Program aplicables directamente al uso de la **Gemini API** (cada abono mensual caduca a los 12 meses).

### Requisitos importantes
- Debes usar la **cuenta `@gmail.com` titular** de la suscripción Google AI Pro (los miembros invitados de un grupo familiar no reciben este crédito).
- Los créditos se consumen **antes** que cualquier saldo propio, pero requieren tener una cuenta de **Google Cloud Billing** vinculada al proyecto de AI Studio.

### Pasos para activarlo (Humano en navegador, ~3 minutos)
1. Entra en **Google AI Studio** (`https://aistudio.google.com`) con tu cuenta Google AI Pro.
2. En el menú lateral izquierdo, busca la tarjeta o aviso **"Claim your monthly API credits"** / **"Claim free API credits"** y sigue el asistente para reclamar el crédito mensual.
3. Vincula tu cuenta de **Google Cloud Billing** al proyecto desde AI Studio:
   - *Nota:* si Google crea una cuenta de facturación prepago (*Cloud Prepay*), puede pedir un pequeño depósito inicial (p. ej. ~$5) para activar el billing; mientras tengas créditos promocionales activos, Google descontará primero de los créditos gratis.
4. **Salvaguarda de coste (muy recomendada):** en Google Cloud Console (`Billing → Budgets & alerts`), crea una alerta de presupuesto en **$9–$10 USD/mes** para recibir aviso por correo antes de tocar saldo real.
5. Genera tu clave `GEMINI_API_KEY` en AI Studio (**Get API key**).

### Dónde guardar la API Key de forma segura (T3 Code lo configura)
Nunca guardes claves dentro de carpetas sincronizadas con Git. Crea un archivo central privado en tu PC:
- **Linux / macOS:** `~/.config/mi-infra/.env.shared` (`chmod 600`)
- **Windows:** `%USERPROFILE%\.config\mi-infra\.env.shared`

```dotenv
GEMINI_API_KEY=AIza...tu_clave_aqui
```
- En tus proyectos locales, los scripts Python leen primero el `.env` local (ignorado por Git) y, si no existe, cargan `~/.config/mi-infra/.env.shared`.
- En tu servidor Oracle, cada app/bot que use Gemini guarda su clave en `/home/<usuario>/apps/<app>/.env` (`chmod 600`).

### Para qué usar la API gratis vs. el chat de T3 Code
- **Chat de T3 Code (Antigravity):** arquitectura, programar, depurar, administrar servidores y decisiones complejas.
- **Gemini API (crédito de $10/mes):** bots 24/7 en Oracle (Telegram/WhatsApp), procesamiento por lotes, cribado masivo de imágenes/documentos/CSVs mediante scripts Python. **Descargar trabajo repetitivo a un script con Gemini API ahorra miles de tokens del chat de T3 Code.**

---

## 1.5 GPUs Gratuitas de Google Colab (~200 Compute Units/mes incluidas en Pro)

Tu suscripción **Google AI Pro** incluye también una bolsa mensual de **Compute Units (CU) en Google Colab** (habitualmente ~200 CU/mes, acumulables durante 90 días) que da acceso a GPUs en la nube (**T4, L4, A100** según disponibilidad), sin pagar Colab Pro aparte.

Lo más potente es que **no hace falta abrir el navegador ni usar notebooks a mano**: Google ofrece el CLI oficial **`google-colab-cli`** para que **T3 Code lance trabajos pesados en GPU directamente desde la terminal**, descargue los resultados y apague la GPU al terminar.

### Instalación y autenticación (T3 Code lo ejecuta)
```bash
# Opción recomendada (con uv) o dentro de un .venv de Python
uv tool install google-colab-cli
# Alternativa con pip:
# python3 -m venv ~/.venvs/colab && ~/.venvs/colab/bin/pip install google-colab-cli
```
Autenticar con tu cuenta titular de **Google AI Pro**:
```bash
colab login
```
Comprobar saldo disponible de Compute Units y sesiones activas:
```bash
colab usage
colab sessions
```

### Cómo lo usa T3 Code en tus proyectos
- **Lanzar un script en GPU bajo demanda:**
  ```bash
  colab run --gpu T4 mi_script_pesado.py
  ```
- **Regla de ahorro de Compute Units:** pide siempre a T3 Code que **cierre/libere la sesión de Colab en cuanto termine de descargar el resultado** para que la GPU no siga consumiendo unidades en vacío.
- **Integración opcional con T3 Code (`Usage → Limits`):** puedes exponer `colab usage` mediante un micro-puente HTTP local en `127.0.0.1:3790/usage` (con caché de 3 min) para ver tus Compute Units restantes directamente dentro de T3 Code junto a tu cuota de Antigravity.

---

## 1.6 GitHub Student Developer Pack + Microsoft Azure for Students (Opcional)

Si eres estudiante (correo universitario/educativo o justificante de matrícula), puedes añadir un **5º motor gratuito** a tu infraestructura: **GitHub Pro / Student Pack** + **$100 USD/año en Microsoft Azure for Students sin tarjeta**.

- **Flujo en dos pasos (por el tiempo de verificación):**
  1. **Solicitar cuanto antes (tarda 2–7 días en aprobarse):** sigue la **Parte 1** de [`EXTRA_GITHUB_AZURE_ESTUDIANTES.md`](EXTRA_GITHUB_AZURE_ESTUDIANTES.md) y deja apuntada la fecha en `ESTADO.md`.
  2. **Cuando llegue la aprobación:** sigue las **Partes 2 y 3** de [`EXTRA_GITHUB_AZURE_ESTUDIANTES.md`](EXTRA_GITHUB_AZURE_ESTUDIANTES.md) para activar Azure, instalar `az` CLI y registrar sus capacidades en el `AGENTS.md` de **T3 Code** y del **servidor Oracle** (para voz TTS/STT, OCR de PDFs, traducción, backups en Azure Blob Storage y cómputo puntual `x86_64`).

---

## 2. GitHub y Política de "Git Automático por Hitos"

### 2.1 Configuración inicial (T3 Code lo verifica/ejecuta)
```bash
gh auth status || gh auth login
gh auth setup-git
git config --global user.name "Tu Nombre"
git config --global user.email "tu_correo@ejemplo.com"
```
Para cada proyecto nuevo, T3 Code puede crear el repositorio privado en GitHub en un comando:
```bash
gh repo create <nombre-proyecto> --private --source=. --remote=origin --push
```

### 2.2 Regla de Git Automático Inteligente
Incluir siempre esta regla en el `AGENTS.md` de cada proyecto:
- **NO hacer commits** por pruebas fallidas ni micro-cambios intermedios.
- **Al cerrar un hito relevante y verificado:**
  1. Actualizar `ESTADO.md` (y `README.md` si cambió la arquitectura).
  2. Comprobar con `git status` que **no hay secretos** (`.env`, `*.key`, `credentials*.json`), ni carpetas de datos (`data/`, `busquedas/`), ni entornos virtuales (`.venv/`, `node_modules/`), ni binarios pesados.
  3. Ejecutar `git add`, `git commit` (mensaje claro) y `git push` automáticamente.

---

## 3. Modelo de Proyectos Optimizado para Mínimo Consumo de Tokens

Este es el patrón que permite trabajar con decenas de proyectos sin desperdiciar cuota ni contexto:

### Principio 1 — Tres archivos troncales ligeros
Cada proyecto tiene siempre en su raíz:
1. **`AGENTS.md` (< 2.5 KB / ~40–60 líneas):** instrucciones operativas estrictas para la IA (entorno, cómo desplegar, qué NO tocar, reglas de tokens y Git). **Es lo que la IA lee siempre automáticamente; si engorda, gasta tokens en cada mensaje.**
2. **`ESTADO.md` (< 100 líneas):** fotografía viva y ultracompacta de *qué funciona ahora* y *qué queda pendiente*. Evita que la IA tenga que leer todo el repositorio al abrir un hilo nuevo.
3. **`README.md`:** documentación de referencia (la IA solo la lee si la necesita).

> **Regla de oro:** si la documentación detallada crece (esquemas largos, arquitectura de muchas apps), sácala a `docs/ARQUITECTURA.md` y pon en `AGENTS.md`: *"Lee `docs/ARQUITECTURA.md` solo cuando la tarea toque infraestructura."*

### Principio 2 — Separar "Capa Motor" vs. "Capa Datos/Ejecuciones"
- **Capa 1 — Motor (en Git):** `scripts/`, `AGENTS.md`, `ESTADO.md`, `README.md`, `requirements.txt`.
- **Capa 2 — Datos / ejecuciones puntuales (en `.gitignore`):** `data/`, `busquedas/`, `outputs/`, `renders/`.
- **Regla de aislamiento en `AGENTS.md`:** *prohibido listar o precargar carpetas de ejecuciones pasadas salvo petición explícita del usuario.*

### Principio 3 — Modo Uso vs. Modo Diseño
- **Modo Uso** (usar la herramienta para un caso concreto): trabajar solo en la carpeta de datos/salida, **sin modificar scripts ni `ESTADO.md`**.
- **Modo Diseño** (mejorar el sistema): modificar el motor, probarlo, actualizar `ESTADO.md` y hacer commit+push.

### Principio 4 — Hábitos de Ahorro de Tokens en T3 Code
- **1 hilo nuevo por tarea o app** (no arrastrar hilos de 100 mensajes cambiando de tema).
- **Usar modelo equilibrado por defecto** (ej. `medium` en lugar de `high` para el día a día; subir esfuerzo solo en depuración muy compleja).
- **`grep` / `rg` antes de `read_file`:** en archivos largos (`app.py`, `index.html`), localizar la función exacta antes de leer, en vez de cargar el archivo entero.
- **Salidas compactas de terminal:** nunca volcar CSVs, JSONs o logs de miles de líneas a `stdout`; filtrar siempre con `head`, `tail` o scripts Python cortos.
- **No abrir subagentes para micro-tareas:** reservar subagentes solo para bloques grandes e independientes; para leer 2 archivos o editar una función, hacerlo en el hilo principal gasta menos tokens.

---

## 4. Plantillas Listas para Copiar en Cualquier Proyecto Nuevo

### Plantilla `AGENTS.md` (ligera, ~1.2 KB)

```markdown
# AGENTS.md — <Nombre del Proyecto>

## 1. Qué es este proyecto y qué leer al empezar
Breve descripción en 2 líneas.
- Al iniciar cualquier hilo, lee `ESTADO.md` (mantenlo < 100 líneas).
- Lee `docs/ARQUITECTURA.md` solo si la tarea toca infraestructura o diseño global.

## 2. Entorno y Comandos Clave
- Entorno Python: `.venv/bin/python` (nunca instalar paquetes globalmente).
- Despliegue (si aplica): `./scripts/deploy.sh <app> [--dry-run]`.
- Variables y API keys: `.env` local (ignorado por Git) o `~/.config/mi-infra/.env.shared`.

## 3. Invariantes y Eficiencia de Tokens
- **Modo uso vs. diseño:** en tareas rutinarias trabaja solo sobre los datos de entrada/salida sin alterar `scripts/` ni la arquitectura base salvo petición explícita.
- **Ahorro de tokens:** usa `rg`/`grep` antes de leer archivos largos; no vuelques salidas extensas por terminal; no inspecciones carpetas ignoradas (`data/`, `outputs/`) salvo que se pida.
- **Seguridad y Git automático:** al cerrar un **hito verificado**, actualiza `ESTADO.md`, comprueba con `git status` que no hay `.env`, claves ni datos privados, y ejecuta `git add`, `git commit` y `git push` automáticamente.
```

### Plantilla `ESTADO.md`

```markdown
# ESTADO.md — <Nombre del Proyecto>

*Última actualización: YYYY-MM-DD*

## Qué funciona ahora
- [x] Infraestructura base inicializada.

## Pendiente / Próximos pasos
- [ ] Siguiente hito concreto.
```

### Plantilla `.gitignore` base

```gitignore
# Secretos y entorno
.env
.env.*
!.env.example
*.key
*.pem
*credentials*.json
*service_account*.json

# Entornos y cachés
.venv/
venv/
__pycache__/
*.pyc
node_modules/
.DS_Store

# Datos locales y salidas
data/
outputs/
busquedas/
*.db
*.sqlite
*.log
```
