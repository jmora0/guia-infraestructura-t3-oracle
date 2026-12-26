# Fase 1 — Arranque desde cero con Gemini Web hasta tener T3 Code funcionando

*Última verificación: diciembre de 2026 · T3 Code v0.1.17*

> [!IMPORTANT]
> **Objetivo de esta primera fase (~10 minutos):** instalar **T3 Code** en tu Mac/PC, conectarlo con tu cuenta **Google AI Pro**, preparar tus carpetas de proyectos y activar la regla global de seguridad para agentes.
> **En cuanto termines el Paso 1.4, cierras Gemini Web y T3 Code toma el relevo.**

---

## Paso previo — Qué copiar y pegar en Gemini Web

1. Abre [**Gemini Web**](https://gemini.google.com) con tu cuenta **Google AI Pro**.
2. En esta misma página de GitHub, pulsa el botón **Raw** (arriba a la derecha) o copia el contenido completo de este archivo (`FASE_1_ARRANQUE_DESDE_GEMINI_WEB.md`) y adjúntalo/pégalo en Gemini Web.
3. Escribe y envía **exactamente este prompt**:

```text
Quiero seguir esta guía de Fase 1 para instalar T3 Code en mi ordenador y conectarlo con mi cuenta Google AI Pro (Antigravity).

Reglas para ti:
- Guíame paso a paso, dame SOLO UN PASO cada vez y espera a que te confirme que funcionó antes de pasar al siguiente.
- Antes de cada paso, explícame en 1 o 2 frases sencillas QUÉ vamos a instalar y PARA QUÉ sirve.
- Minimiza lo que tengo que hacer manualmente: dame comandos exactos de copiar y pegar para mi sistema operativo.
- Nunca me pidas contraseñas, API keys ni tokens en este chat.
- Trata esta guía como referencia adaptable: si algún menú, comando o herramienta ha cambiado o no está disponible en mi equipo, improvisa una alternativa equivalente y segura explicándome el ajuste.
- Empieza preguntándome qué sistema operativo uso (macOS Apple Silicon, macOS Intel, Windows o Linux).
```

> [!TIP]
> A partir de aquí, **deja que Gemini Web te guíe**. El resto de esta página contiene las instrucciones técnicas exactas que Gemini Web seguirá contigo paso a paso.

---

## Instrucciones técnicas para la IA (Gemini Web)

Sigue este orden para no mezclar capas y no saltes al paso siguiente hasta que el usuario confirme el resultado actual; si el entorno difiere o algún comando/menú ha cambiado, adapta el instalador o usa una alternativa equivalente y segura explicándolo brevemente.

### Paso 1.1 — Instalar T3 Code (App de escritorio o CLI)

Explica la diferencia al usuario:
- **App de escritorio** (recomendada para la mayoría): ventana gráfica lista para usar con terminal y navegador integrados.
- **CLI (`t3`)**: útil para lanzar T3 en terminal, servidores remotos sin escritorio o automatización.

Pide al usuario que ejecute el comando según su sistema operativo:

- **macOS Apple Silicon (Terminal):**
  ```bash
  brew install --cask t3-code
  ```
  *(Si no tiene Homebrew, puede descargar el `.dmg` oficial desde GitHub Releases o usar el instalador CLI `curl -fsSL https://t3.codes/install.sh | sh`.)*
- **macOS Intel:**
  Descarga e instala la **app de escritorio (`.dmg` oficial)** desde GitHub Releases (o `brew install --cask t3-code` si usa Homebrew). *Nota: no existe binario CLI independiente oficial para macOS Intel; usa la app de escritorio.*
- **Windows (PowerShell):**
  ```powershell
  winget install T3Tools.T3Code
  ```
  *(Alternativa CLI: `irm https://t3.codes/install.ps1 | iex` o el instalador oficial de GitHub Releases.)*
- **Linux (Debian/Ubuntu):**
  Descargar el `.deb` oficial desde GitHub Releases (`sudo apt install ./T3-Code-*.deb`) o instalar vía CLI:
  ```bash
  curl -fsSL https://t3.codes/install.sh | sh
  ```

Indica al usuario que abra **T3 Code** una vez instalado.

---

### Paso 1.2 — Activar Antigravity y conectar la cuenta Google AI Pro

Guía al usuario dentro de la interfaz de T3 Code:

1. Si es el primer arranque, completa el asistente **`Welcome → Set up`** (o abre directamente **Settings → Providers**).
2. Localiza **Antigravity** y activa el interruptor (**Enable**).
3. Si no tienes ya `agy` instalado y compatible en tu `PATH`, pulsa **Install Antigravity** para que T3 Code descargue el runtime gestionado. *(Si ya hay un `agy` compatible en `PATH`, T3 Code puede reutilizarlo sin volver a descargarlo.)*
4. Pulsa **Sign in** y completa el inicio de sesión en el navegador con tu cuenta **Google AI Pro**.
5. Deja seleccionado **`Orchestrator`** (combina un planificador inteligente con un ejecutor rápido para ahorrar cuota) o, si tu plan no lo muestra, un modelo equilibrado en esfuerzo **`medium`**.

> [!NOTE]
> **Disponibilidad según plan:** los planes **Free**, **Google AI Plus** y las **pruebas gratuitas/promocionales** de Pro no incluyen el mismo catálogo de modelos ni los mismos créditos que una suscripción **Google AI Pro de pago** (por ejemplo, modelos como Neon/Carbon u Orchestrator pueden no aparecer en pruebas).

---

### Paso 1.3 — Instalar Git, GitHub CLI (`gh`) y comprobar Python / OpenSSH

Comprueba primero qué está instalado (`git --version`, `gh --version`, `ssh -V` y `python3 --version` o `py --version` en Windows). Instala solo lo que falte:

- **macOS:**
  - Con Homebrew:
    ```bash
    brew install git gh
    ```
  - Sin Homebrew: instala las *Command Line Tools* (`xcode-select --install`, que incluyen `git`, `python3` y `ssh`) y descarga **GitHub CLI** desde el instalador `.pkg` oficial en `https://cli.github.com/`.
- **Windows (PowerShell):**
  ```powershell
  winget install --id Git.Git -e --source winget
  winget install --id GitHub.cli -e --source winget
  ```
  *(Comprueba también `py --version` o `python --version`; si falta Python, `winget install --id Python.Python.3.12 -e --source winget`. Cierra y reabre T3 Code tras instalar para recargar el `PATH`.)*
  > [!TIP]
  > **Windows nativo vs WSL2:** PowerShell sirve para las Fases 1 y 2, pero si más adelante vas a usar **`deploy.sh`** (Bash) o **`google-colab-cli`** (oficialmente macOS/Linux), te resultará mucho más cómodo instalar **WSL2** (`wsl --install`) o usar **Git Bash** para `deploy.sh`.
- **Linux (Debian/Ubuntu):**
  ```bash
  sudo apt update && sudo apt install -y git gh python3 python3-venv openssh-client curl
  ```

*(La autenticación `gh auth login` y la revisión de `git config` se completan en el relevo a T3 Code para ahorrar pasos aquí.)*

---

### Paso 1.4 — Crear tu carpeta raíz de proyectos y abrirla en T3 Code

Elige **una única carpeta raíz limpia** donde vivirán todos tus proyectos como **repositorios hermanos** (sin anidar repos Git unos dentro de otros):
- **`infraestructura-local/`** → gestión de tu Mac/PC, T3 Code y herramientas CLI.
- **`servidor-oracle/`** → gestión de tu servidor en Oracle Cloud y tus apps web/bots.
- **`guia-infraestructura-t3-oracle/`** → copia de esta guía (actualizable con `git pull`).

- **macOS / Linux:**
  ```bash
  mkdir -p ~/proyectos/infraestructura-local ~/proyectos/servidor-oracle
  ```
- **Windows (PowerShell):**
  ```powershell
  mkdir "$HOME\proyectos\infraestructura-local", "$HOME\proyectos\servidor-oracle" -Force
  ```

Indica al usuario que:
1. En **T3 Code**, pulse **Add Project / Abrir carpeta** y seleccione `infraestructura-local`.
2. Abra un hilo nuevo en `infraestructura-local` y pegue el **Prompt de relevo** de abajo.

---

## Verificación de salida de Fase 1

- [ ] **T3 Code** abre correctamente en tu Mac/PC.
- [ ] **Antigravity** está conectado a tu cuenta **Google AI Pro**.
- [ ] `git`, `gh`, `ssh` y Python 3 están disponibles en terminal.
- [ ] El proyecto `infraestructura-local` está abierto en **T3 Code**.

---

## Relevo a T3 Code (copia y pega esto en tu primer hilo de T3 Code)

> [!TIP]
> Mientras T3 Code trabaja en esto, lee [**`GUIA_USO_T3_CODE_Y_AGENTES.md`**](GUIA_USO_T3_CODE_Y_AGENTES.md) (5 minutos) para dominar Orchestrator, cuotas nativas, permisos, worktrees y acceso móvil.

```text
Hola, acabo de terminar la Fase 1 y ya estoy dentro de T3 Code en mi carpeta `infraestructura-local`.

Reglas para todo el proceso:
- Automatiza todo lo que puedas en terminal/archivos, pero antes de cada bloque explícame en 2-3 líneas qué vas a hacer y por qué.
- Nunca me pidas API keys, tokens ni contraseñas en texto plano en el chat; usa canales privados (entrada privada de secretos de T3 o edición directa en terminal).
- Trata esta guía como una referencia adaptable, no un guión rígido: si algún comando, versión, interfaz o servicio cambió, o si me falta alguna herramienta/cuenta, improvisa una alternativa equivalente y segura (respetando siempre las reglas de seguridad, sin eludir bloqueos institucionales y preguntándome antes de cualquier paso con posible coste).
- Antes de ejecutar cambios que puedan generar facturación o modificar permisos/infraestructura crítica, pregúntame.

Haz esto en orden:
1. Comprueba `git`, `gh`, `ssh` y Python (`python3` o `py`/`python`, y `python3 -m venv` si estoy en Linux).
2. Verifica mi sesión de GitHub (`gh auth status`); si falta, guíame para hacer `gh auth login`. Comprueba `git config --global user.name` y `user.email`: **no sobrescribas** valores que ya estén configurados; si faltan, pregúntamelos y configúralos junto con `gh auth setup-git`.
3. Clona el repositorio público `https://github.com/jmora0/guia-infraestructura-t3-oracle.git` como repositorio hermano en `../guia-infraestructura-t3-oracle` (si ya existe, haz solo `git pull --ff-only`).
4. Instala la regla global anti prompt-injection copiando o enlazando `../guia-infraestructura-t3-oracle/plantillas/SEGURIDAD_AGENTES.md` a `~/.gemini/GEMINI.md` (y `~/.codex/AGENTS.md` si uso Codex), avisándome antes si alguno de esos archivos ya existe para no sobrescribirlo.
5. Inicializa (sin sobrescribir archivos existentes) `infraestructura-local` y `../servidor-oracle` usando las plantillas de `../guia-infraestructura-t3-oracle/plantillas/` (`AGENTS.template.md` → `AGENTS.md`, `ESTADO.template.md` → `ESTADO.md`, `gitignore.template` → `.gitignore`). En `../servidor-oracle`, copia además `deploy.sh` a `scripts/deploy.sh` (`chmod +x` en Unix) y `dockerignore.template` como referencia en `docs/dockerignore.template`.
6. Pregúntame si soy estudiante: si es así, recuérdame revisar `../guia-infraestructura-t3-oracle/EXTRA_GITHUB_AZURE_ESTUDIANTES.md` (Parte 1) cuanto antes porque la aprobación del Student Pack tarda 2-7 días.
7. Cuando todo esté listo, lee `../guia-infraestructura-t3-oracle/FASE_2_SERVIDOR_ORACLE_GRATIS.md` y guíame paso a paso para crear mi servidor en Oracle Cloud.
```
