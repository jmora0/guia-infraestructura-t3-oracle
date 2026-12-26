# Fase 4 — Crédito API Pro ($10/mes), GPUs de Google Colab, GitHub y Modelo Low-Token

*Última verificación: diciembre de 2026 · T3 Code v0.1.17*

> **Ejecutada desde T3 Code.**
> **Objetivo de esta capa:** aprovechar los beneficios de tu suscripción **Google AI Pro** (crédito mensual de **Gemini API** + **GPUs de Google Colab** desde terminal), configurar **GitHub por hitos** de forma segura y usar las plantillas únicas de [`plantillas/`](plantillas/) para trabajar con bajo consumo de tokens.

---

## 0. Qué motor usar para cada trabajo (Mapa de decisión)

| Recurso | Coste / Elegibilidad | Para qué usarlo | Para qué NO usarlo |
| :--- | :--- | :--- | :--- |
| **T3 Code + Antigravity (Chat)** | Incluido en Google AI Pro | Programar, diseñar, depurar, administrar Oracle, orquestar scripts y subagentes. | Procesar cientos de archivos uno a uno dentro del chat (quema cuota). |
| **Gemini API ($10/mes)** | Incluido para titulares AI Pro elegibles *(requiere billing / saldo Prepay positivo)* | Bots 24/7 en Oracle, scripts de cribado masivo, resúmenes por lotes. | Chat interactivo de programación (para eso ya tienes T3 Code). |
| **Oracle Cloud Always Free** | Objetivo 0 €/mes *(2 OCPU / 12 GB Free; hasta 4 / 24 GB en PAYG)* | Webapps 24/7, bots, bases de datos, Caddy HTTPS, automatizaciones ligeras. | Render pesado de IA/vídeo o modelos que requieren GPU dedicada. |
| **Google Colab GPU (~200 CU/mes)** | Sujeto a elegibilidad de cuenta y región | Tareas pesadas puntuales con GPU (**T4, L4, A100** según disponibilidad): Whisper, audio, ML pesado. | Servicios 24/7 (consume Compute Units por hora y se libera al terminar). |
| **GitHub Student + Azure for Students** *(opcional)* | $100 crédito/año sin tarjeta *(elegibilidad propia)* | Voz TTS/STT, OCR de PDFs, traducción, backups cifrados en Blob Hot, cómputo puntual `x86_64`, GitHub Pro/Copilot y dominio gratis 1 año. | Servicios 24/7 pesados (usa Oracle para no drenar el crédito de Azure). |

---

## 1. Crédito Mensual de Gemini API ($10 USD/mes) en Google AI Pro

Una suscripción activa de **Google AI Pro** incluye **$10 USD/mes** en créditos promocionales aplicables a la **Gemini API** (cada abono mensual caduca a los 12 meses).

### Requisitos y avisos de facturación importantes
- Debes usar la **cuenta `@gmail.com` titular** de Google AI Pro (los miembros invitados de un grupo familiar y las pruebas gratuitas no reciben este crédito).
- Hay que **activar el perfil de Google Developer Program** asociado a tu cuenta titular y vincular una cuenta de **Google Cloud Billing** al proyecto en AI Studio.
- **Cuentas prepago (*Cloud Prepay*):** aunque tengas créditos promocionales activos, si la cuenta es Prepay necesita un **saldo prepago positivo**; de lo contrario, una clave válida puede devolver **`HTTP 402`** hasta añadir el depósito mínimo.
- **Crédito de bienvenida general de GCP:** los créditos generales de bienvenida de Google Cloud (en altas posteriores al 2 de marzo de 2026) **no cubren el consumo de la Gemini API**.
- **Topes y alertas recomendadas:**
  1. Configura un **límite mensual de gasto** en AI Studio.
  2. Configura una **alerta de presupuesto en Google Cloud** (`Billing → Budgets & alerts`) al 80–90 % de $10 (ten en cuenta que los informes de facturación tienen cierto retraso).
  3. Mantén desactivada la **recarga automática** si no deseas cargos inesperados.

### Pasos para activarlo (Humano en navegador, ~3–5 min)
1. Activa tu perfil en **Google Developer Program** con tu cuenta Google AI Pro titular y reclama el beneficio de créditos API si aparece disponible.
2. Entra en **Google AI Studio** (`https://aistudio.google.com`), vincula el proyecto/billing y reclama los créditos mensuales si aparece el aviso.
3. Configura el límite mensual y la alerta de presupuesto, y genera tu clave `GEMINI_API_KEY` (**Get API key**).

### Dónde guardar la clave de forma segura
Nunca la pegues en el chat ni la guardes en carpetas de Git. Guárdala fuera del repositorio:
- **Linux / macOS:** `~/.config/mi-infra/.env.shared` (`chmod 600`)
- **Windows:** `%USERPROFILE%\.config\mi-infra\.env.shared`

```dotenv
GEMINI_API_KEY=TU_CLAVE_GEMINI_AQUI
```
*(Nota: Google AI Studio emite un nuevo formato de claves desde mayo de 2026; no presupongas un prefijo fijo.)*

En Oracle, cada app o bot guarda únicamente la clave que necesita en `/home/<usuario>/apps/<app>/.env` (`chmod 600`).

### Verificación mínima de la clave (sin imprimirla)
Ejecuta una petición ligera de listado de modelos para diagnosticar el estado real (en Windows PowerShell 5.1 usa `curl.exe`):

```bash
# Carga la clave sin mostrarla en pantalla ni en el historial
set -a && source ~/.config/mi-infra/.env.shared && set +a
CODE="$(curl -sS -o /dev/null -w '%{http_code}' \
  -H "x-goog-api-key: ${GEMINI_API_KEY}" \
  "https://generativelanguage.googleapis.com/v1beta/models")"
echo "HTTP ${CODE}"
```

| Código | Qué significa | Qué hacer |
| :---: | :--- | :--- |
| **`200`** | Clave operativa. | Lista para usar en scripts y bots. |
| **`401` / `403`** | Clave inválida, mal copiada o sin permisos. | Revisa el valor en `.env.shared` o las restricciones en AI Studio. |
| **`402`** | Billing/Prepay sin saldo positivo o bloqueado. | Revisa el depósito mínimo en Cloud Prepay / estado del billing. |
| **`429`** | Cuota o límite de tasa alcanzado. | Espera, reduce concurrencia o revisa límites del proyecto. |
| **`503`** | Servicio temporalmente no disponible. | Reintenta más tarde con espera progresiva. |

---

## 1.5 GPUs de Google Colab (`google-colab-cli`, ~200 CU/mes*)

*\*Sujeto a elegibilidad de la cuenta titular, edad, país y condiciones del plan; las GPUs concretas dependen de la disponibilidad en cada momento.*

### Requisitos de compatibilidad
- **Python ≥ 3.12**
- **macOS y Linux** con soporte oficial.
- **Windows:** ejecuta `google-colab-cli` dentro de **WSL2** (Ubuntu), no en PowerShell/CMD nativo.

### Instalación y autenticación
Opción A (recomendada con **`uv`**):
```bash
# Instalar uv si no lo tienes:
curl -LsSf https://astral.sh/uv/install.sh | sh
# Instalar google-colab-cli:
uv tool install google-colab-cli
```

Opción B (con **`venv`** estándar de Python 3.12+, añadiendo su `bin/` al `PATH`):
```bash
python3 -m venv ~/.venvs/colab
~/.venvs/colab/bin/pip install google-colab-cli
export PATH="$HOME/.venvs/colab/bin:$PATH"
```

**Autenticación y consulta de saldo:** el flujo OAuth2 se dispara automáticamente al ejecutar un comando autenticado como `colab usage`:
```bash
colab usage
colab sessions
```
*(Consejo: ejecuta `colab skill` para leer las instrucciones integradas del CLI pensadas para agentes de IA.)*

### Dos flujos de trabajo (ahorrar Compute Units)
1. **Trabajo efímero sin ficheros de salida (`colab run`):** levanta la GPU, ejecuta el script y **apaga la VM automáticamente** al terminar (salvo `--keep`):
   ```bash
   colab run --gpu T4 mi_script_pesado.py
   ```
2. **Trabajo con artefactos de salida (`new → exec → download → stop`):** cuando necesitas descargar modelos, audio o datos antes de liberar la máquina:
   ```bash
   colab new -s job1 --gpu T4
   colab upload -s job1 entrada.wav /content/entrada.wav
   colab exec -s job1 -f procesar.py
   colab download -s job1 /content/salida.wav ./salida.wav
   colab stop -s job1
   ```
   *(Confirma con `colab sessions` que no queda ninguna sesión abierta consumiendo unidades.)*

---

## 1.6 GitHub Student Developer Pack + Azure for Students (Opcional)

Si eres estudiante y cumples los requisitos de elegibilidad de cada programa:
1. **Día 0 (tarda 2–7 días):** solicita el Student Pack con la **Parte 1** de [`EXTRA_GITHUB_AZURE_ESTUDIANTES.md`](EXTRA_GITHUB_AZURE_ESTUDIANTES.md).
2. **Tras aprobación:** sigue las **Partes 2 y 3** para activar Azure for Students (si eres elegible) y registrarlo en `AGENTS.md` y Oracle.

---

## 2. GitHub y Política Segura de "Git por Hitos"

### 2.1 Verificación inicial (sin sobrescribir configuración existente)
Comprueba primero si ya tienes sesión y configuración Git (evitando `||`, que falla en Windows PowerShell 5.1):

```bash
gh auth status
git config --global --get user.name
git config --global --get user.email
```
Si falta autenticación, ejecuta `gh auth login` y después `gh auth setup-git`. Configura `user.name` y `user.email` **solo si estaban vacíos**.

Para publicar un proyecto nuevo en un repositorio privado de GitHub, asegúrate de tener **al menos un commit local** y sustituye `mi-proyecto` por el nombre real:
```bash
git add -A && git commit -m "chore: estructura inicial"
gh repo create mi-proyecto --private --source=. --remote=origin --push
```

### 2.2 Política de Git por hitos verificados
- **No hagas commits** por pruebas fallidas ni cambios intermedios sin verificar.
- **Antes de cada commit:**
  1. Actualiza `ESTADO.md`.
  2. Revisa `git status` **y** `git diff --cached --name-only` (y comprueba que el diff preparado **no** contiene `.env*`, claves, tokens, `rclone.conf` ni datos personales).
  3. Ejecuta `git commit` con mensaje claro.
- **Antes de cada `git push`:** confirma que el remoto `origin` es el destino ya autorizado por el usuario para ese proyecto.

---

## 3. Modelo de Proyectos Low-Token y Fuente Única de Plantillas

### Principios para gastar muchos menos tokens
1. **Tres archivos troncales:** `AGENTS.md` corto (< 2.5 KB), `ESTADO.md` vivo (< 100 líneas, separando recursos **disponibles**, **activados** y **verificados**) y `README.md` de consulta puntual. Si la documentación técnica crece, muévela a `docs/ARQUITECTURA.md`.
2. **Separar motor vs datos:** el código va en Git; `data/`, `outputs/`, `renders/` y `busquedas/` van en `.gitignore`. No pidas ni permitas inspeccionar carpetas de ejecuciones pasadas salvo necesidad.
3. **Modo Uso vs Modo Diseño:** al usar una herramienta para una tarea concreta, no modifiques `scripts/` ni `ESTADO.md`.
4. **Hábitos en T3 Code:** 1 hilo por tarea, `Orchestrator` (o `medium`) por defecto, `rg`/`grep` antes de `read_file`, salidas de terminal acotadas y subagentes solo para bloques grandes independientes.

### Plantillas oficiales (fuente única en [`plantillas/`](plantillas/))

No duplicamos el contenido en esta página para evitar versiones desactualizadas. Copia directamente desde `../guia-infraestructura-t3-oracle/plantillas/`:

| Plantilla | Destino habitual | Para qué sirve |
| :--- | :--- | :--- |
| [`AGENTS.template.md`](plantillas/AGENTS.template.md) | `AGENTS.md` | Instrucciones compactas para la IA (recursos en estado editable, seguridad y Git). |
| [`ESTADO.template.md`](plantillas/ESTADO.template.md) | `ESTADO.md` | Fotografía viva del proyecto separando hecho vs pendiente. |
| [`SEGURIDAD_AGENTES.md`](plantillas/SEGURIDAD_AGENTES.md) | `~/.gemini/GEMINI.md` / `~/.codex/AGENTS.md` | Regla global anti prompt-injection y protección de secretos. |
| [`gitignore.template`](plantillas/gitignore.template) | `.gitignore` | Bloquea `.env*`, claves, `rclone.conf`, SQLite WAL, `renders/`, `data/`, etc. |
| [`dockerignore.template`](plantillas/dockerignore.template) | `<app>/.dockerignore` | Impide que secretos o datos entren en la imagen Docker. |
| [`deploy.sh`](plantillas/deploy.sh) | `servidor-oracle/scripts/deploy.sh` | Despliegue validado con bloqueo, `--wait` y `--rollback`. |
| [`backup.sh`](plantillas/backup.sh) | `oracle:~/scripts/backup.sh` | Backups consistentes SQLite/PostgreSQL con verificación SHA-256. |
| [`restore.sh`](plantillas/restore.sh) | `oracle:~/scripts/restore.sh` | Restauración aislada con comprobación de integridad. |

---

## Criterio de salida de Fase 4
- [ ] Si reclamaste el crédito de Gemini API: prueba de listado devuelve `HTTP 200`, clave guardada solo en `.env.shared` (`chmod 600`) y topes/alertas configurados.
- [ ] Si elegiste Colab GPU (macOS/Linux o WSL2): `colab usage` funciona sin sesiones huérfanas.
- [ ] `gh auth status` activo y plantillas copiadas desde [`plantillas/`](plantillas/).
- [ ] Backups cifrados configurados y probados en [`EXTRA_BACKUPS_Y_RESTAURACION.md`](EXTRA_BACKUPS_Y_RESTAURACION.md).
