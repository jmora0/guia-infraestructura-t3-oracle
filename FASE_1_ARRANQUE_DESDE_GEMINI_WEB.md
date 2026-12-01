# Fase 1 — Arranque desde cero con Gemini Web hasta tener T3 Code funcionando

> [!IMPORTANT]
> **Objetivo de esta primera fase (~10 minutos):** instalar **T3 Code** en tu Mac/PC, conectarlo con tu cuenta **Google AI Pro** y preparar tu carpeta de proyectos haciendo el mínimo trabajo manual posible.
> **En cuanto termines el Paso 1.4, cierras Gemini Web y T3 Code toma el relevo de forma autónoma.**

---

## Paso previo — Qué copiar y pegar en Gemini Web

1. Abre [**Gemini Web**](https://gemini.google.com) con tu cuenta **Google AI Pro**.
2. En esta misma página de GitHub, pulsa el botón **Raw** (arriba a la derecha) o copia el contenido completo de este archivo (`FASE_1_ARRANQUE_DESDE_GEMINI_WEB.md`) y adjúntalo/pégalo en Gemini Web.
3. Escribe y envía **exactamente este prompt** *(usa el botón de copiar de la esquina superior derecha)*:

```text
Quiero seguir esta guía de Fase 1 para instalar T3 Code en mi ordenador y conectarlo con mi cuenta Google AI Pro (Antigravity).

Reglas para ti:
- Guíame paso a paso, dame SOLO UN PASO cada vez y espera a que te confirme que funcionó antes de pasar al siguiente.
- Antes de cada paso, explícame en 1 o 2 frases sencillas QUÉ vamos a instalar y PARA QUÉ sirve, para que yo entienda siempre lo que estoy haciendo.
- Minimiza lo que tengo que hacer manualmente: dame comandos exactos de copiar y pegar para mi sistema operativo.
- Empieza preguntándome qué sistema operativo uso (macOS, Windows o Linux).
```

> [!TIP]
> A partir de aquí, **deja que Gemini Web te guíe**. El resto de esta página contiene las instrucciones técnicas exactas que Gemini Web va a seguir contigo paso a paso.

---

## Instrucciones técnicas para la IA (Gemini Web)

Sigue este orden estricto. No saltes al paso siguiente hasta que el usuario confirme el resultado del paso actual.

### Paso 1.1 — Instalar T3 Code (App de escritorio recomendada)

Pide al usuario que ejecute el comando de su sistema operativo en la Terminal (Terminal en macOS/Linux, PowerShell en Windows):

- **macOS (Terminal):**
  ```bash
  brew install --cask t3-code
  ```
  *(Si no tiene Homebrew instalado, puede usar el instalador directo CLI `curl -fsSL https://t3.codes/install.sh | sh` o descargar el `.dmg` oficial.)*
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

1. Abrir **Settings → Providers** (Ajustes → Proveedores).
2. Localizar **Antigravity** y activar el interruptor (**Enable**).
3. Pulsar **Install Antigravity** para que T3 Code descargue e instale automáticamente el runtime gestionado para su sistema operativo.
4. Pulsar **Sign in** y completar el inicio de sesión en el navegador con su cuenta **Google AI Pro**.
5. Confirmar que aparece conectado y dejar seleccionado el modelo principal en esfuerzo **`medium`** por defecto (equilibrio óptimo entre calidad y consumo de cuota).

---

### Paso 1.3 — Instalar Git y GitHub CLI (`gh`)

Comprueba si ya están instalados (`git --version` y `gh --version`). Si faltan:

- **macOS:**
  ```bash
  brew install git gh
  ```
- **Windows (PowerShell):**
  ```powershell
  winget install --id Git.Git -e --source winget
  winget install --id GitHub.cli -e --source winget
  ```
  *(En Windows, cerrar y reabrir T3 Code tras instalar para que cargue el nuevo `PATH`.)*
- **Linux (Debian/Ubuntu):**
  ```bash
  sudo apt update && sudo apt install -y git gh
  ```

*(La autenticación `gh auth login` y `git config` las terminará T3 Code en el relevo para ahorrar pasos aquí.)*

---

### Paso 1.4 — Crear tu carpeta raíz de proyectos y abrirla en T3 Code

Elige **una única carpeta raíz limpia** en tu Mac/PC donde vivirán todos tus proyectos y su conocimiento (por ejemplo `~/proyectos/`). Dentro crearemos **dos proyectos separados desde el principio**:
- **`infraestructura-local/`** → gestión de tu Mac/PC, T3 Code, herramientas CLI y esta guía.
- **`servidor-oracle/`** → gestión de tu servidor gratuito en Oracle Cloud y todas tus futuras aplicaciones web y bots.

- **macOS / Linux:**
  ```bash
  mkdir -p ~/proyectos/infraestructura-local/docs ~/proyectos/servidor-oracle
  ```
- **Windows (PowerShell):**
  ```powershell
  mkdir "$HOME\proyectos\infraestructura-local\docs", "$HOME\proyectos\servidor-oracle" -Force
  ```

Indica al usuario que:
1. En **T3 Code**, pulse **Add Project / Abrir carpeta** y seleccione `infraestructura-local`.
2. Abra un hilo nuevo en `infraestructura-local` y pegue el **Prompt de relevo** de abajo (T3 Code iniciará sesión en GitHub y clonará esta guía directamente dentro de `docs/guia/`).

---

## Verificación de salida de Fase 1

- [ ] **T3 Code** abre correctamente en tu Mac/PC.
- [ ] **Antigravity** está conectado a tu cuenta **Google AI Pro**.
- [ ] `git` y `gh` están instalados.
- [ ] El proyecto `infraestructura-local` está abierto en **T3 Code**.

---

## Relevo a T3 Code (copia y pega esto en tu primer hilo de T3 Code)

> [!TIP]
> Mientras T3 Code trabaja en esto, puedes leer [**`GUIA_USO_T3_CODE_Y_AGENTES.md`**](GUIA_USO_T3_CODE_Y_AGENTES.md) (5 minutos) para dominar proyectos, hilos, agentes y cuotas.

```text
Hola, acabo de terminar la Fase 1 y ya estoy dentro de T3 Code en mi carpeta `infraestructura-local`.

Regla importante para todo el proceso: automatiza tú todo lo que puedas en terminal/archivos, pero antes de cada bloque explícame en 2-3 líneas claras qué vas a hacer y por qué, para que yo entienda toda mi infraestructura.

Haz esto en orden:
1. Comprueba que tienes acceso a `git`, `gh`, `python3` y `ssh` en mi terminal.
2. Verifica mi sesión de GitHub (`gh auth status`); si falta, guíame para hacer `gh auth login` y configura `gh auth setup-git` más mi `git config --global user.name` y `user.email`.
3. Clona el repositorio privado de la guía (`jmora0/guia-infraestructura-t3-oracle`) dentro de `docs/guia/` (sin el `.git` o como referencia de lectura) para tener aquí las Fases 2, 3, 4 y la carpeta `plantillas/`.
4. Inicializa el repositorio Git de `infraestructura-local` y el de `../servidor-oracle` usando las plantillas de `docs/guia/plantillas/` (`AGENTS.md`, `ESTADO.md`, `.gitignore`).
5. Pregúntame si tengo correo de estudiante: si es así, recuérdame enviar ya la solicitud de **GitHub Student Developer Pack** siguiendo la Parte 1 de `docs/guia/EXTRA_GITHUB_AZURE_ESTUDIANTES.md` (porque tarda 2-7 días en aprobarse) y apúntalo en `ESTADO.md` para configurarlo cuando llegue la aprobación.
6. En cuanto esté listo, lee `docs/guia/FASE_2_SERVIDOR_ORACLE_GRATIS.md` y guíame paso a paso para crear mi servidor gratuito en Oracle Cloud.
```
