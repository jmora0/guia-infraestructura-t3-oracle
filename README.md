# Guía de Infraestructura Replicable (T3 Code + Oracle Cloud Gratis + GPU Colab)

Guía modular, paso a paso y **diseñada para que la ejecute tu propia IA** con la mínima intervención manual posible. Te permite montar una infraestructura profesional completa **a coste 0 €/mes adicionales** (exprimiendo tu suscripción **Google AI Pro**), directamente desde tu Mac o PC.

> [!IMPORTANT]
> ### Empieza aquí (te llevará menos de 2 minutos arrancar)
> No intentes leer ni ejecutar todo a mano. Esta guía está pensada para ir **por capas**:
> 1. **Paso 1:** Abre [**`FASE_1_ARRANQUE_DESDE_GEMINI_WEB.md`**](FASE_1_ARRANQUE_DESDE_GEMINI_WEB.md) y sigue el recuadro **"Qué copiar y pegar en Gemini Web"**.
> 2. **Paso 2:** En unos 10 minutos tendrás **T3 Code** instalado y conectado a tu cuenta Google AI Pro.
> 3. **Paso 3:** A partir de ahí **cierras Gemini Web**, abres tu carpeta en **T3 Code**, y **tu IA se encarga de automatizar las Fases 2, 3 y 4** explicándote en lenguaje claro qué va haciendo en cada paso.

---

## 1. Qué vas a montar (Arquitectura Final)

```mermaid
flowchart LR
    PC["Tu Mac / PC\nT3 Code + Antigravity (Google AI Pro)\nGit + gh CLI + Tailscale + colab + az CLI"]
    GH["GitHub (+ Student Pack opcional)\nRepositorios privados · Actions · Models"]
    API["Google AI Studio / Gemini API\n(Crédito gratis $10/mes Pro)"]
    GPU["Google Colab GPU\n(~200 CU/mes Pro: T4 / L4 / A100)\nJobs pesados bajo demanda"]
    OCI["Oracle Cloud Always Free\nUbuntu 24.04 ARM64 · 4 OCPU · 24 GB RAM\nDocker + Caddy HTTPS + DuckDNS"]
    AZ["Azure for Students (Opcional)\n$100/año sin tarjeta\nSpeech · OCR · Blob Backups · x86 puntual"]

    PC -- "SSH privado vía Tailscale\n(ssh oracle + deploy.sh)" --> OCI
    PC -- "Push por hitos" --> GH
    PC -- "Scripts / cribado masivo" --> API
    PC -- "colab run --gpu T4/A100" --> GPU
    PC -- "az CLI / servicios puntuales" --> AZ
    OCI -- "Bots / Webapps 24/7 con IA" --> API
    OCI -- "OCR · TTS · Backups Blob" --> AZ
```

Tu suscripción **Google AI Pro** + **Oracle Cloud Always Free** te da **4 motores complementarios** (ampliables a **5** si eres estudiante) coordinados desde **T3 Code**:
1. **Centro de mando en tu Mac/PC (T3 Code + Antigravity):** programa, gestiona tus proyectos, sube cambios a GitHub y administra tu servidor remoto por SSH.
2. **Servidor en la nube 24/7 gratis (Oracle Cloud Always Free):** hasta **4 OCPU ARM64, 24 GB RAM y 200 GB de disco** con Docker, **DuckDNS** (subdominio gratuito), **Caddy** (HTTPS automático) y acceso privado vía **Tailscale** (`ssh oracle`) para publicar tus propias **aplicaciones web** y bots.
3. **API de IA gratuita mensual ($10 USD/mes):** crédito incluido con Google AI Pro en Google AI Studio para tus bots 24/7 y automatizaciones.
4. **GPUs en la nube incluidas (~200 Compute Units/mes en Google Colab):** acceso desde la terminal de T3 Code (`google-colab-cli`) a GPUs T4, L4 o A100 para trabajos pesados bajo demanda.
5. ***(Opcional si eres estudiante)* GitHub Student Pack + Azure for Students ($100 USD/año sin tarjeta):** servicios cognitivos (voz TTS/STT, OCR de PDFs, traducción), backups de Oracle en Azure Blob Storage, cómputo puntual `x86_64`, GitHub Pro/Models y dominio propio gratis 1 año.

---

## 2. Mapa del Repositorio (Índice de Capas)

| Orden | Archivo | Quién lo ejecuta | Qué conseguirás |
| :---: | :--- | :--- | :--- |
| **1** | [**`FASE_1_ARRANQUE_DESDE_GEMINI_WEB.md`**](FASE_1_ARRANQUE_DESDE_GEMINI_WEB.md) | **Gemini Web** → Tú | Instalar **T3 Code**, conectar **Antigravity (Pro)**, instalar Git/`gh` y preparar tu carpeta raíz de proyectos. |
| **2** | [**`GUIA_USO_T3_CODE_Y_AGENTES.md`**](GUIA_USO_T3_CODE_Y_AGENTES.md) | Lectura rápida | Entender cómo usar **T3 Code**, organizar tus proyectos (`infraestructura-local` y `servidor-oracle`), hilos, agentes y cuotas. |
| **3** | [**`FASE_2_SERVIDOR_ORACLE_GRATIS.md`**](FASE_2_SERVIDOR_ORACLE_GRATIS.md) | Tú (web) + **T3 Code** | Conseguir tu VM gratuita **ARM64 (4 OCPU / 24 GB RAM)** en Oracle Cloud, generar claves SSH y abrir puertos 80/443. |
| **4** | [**`FASE_3_RED_SEGURA_Y_STACK_BASE.md`**](FASE_3_RED_SEGURA_Y_STACK_BASE.md) | **T3 Code** (autónomo) | Configurar **Tailscale**, `ssh oracle`, **Docker**, **DuckDNS + Caddy HTTPS**, publicación de apps web, `deploy.sh` y backups. |
| **5** | [**`FASE_4_API_PRO_GITHUB_Y_MODELO_PROYECTOS.md`**](FASE_4_API_PRO_GITHUB_Y_MODELO_PROYECTOS.md) | **T3 Code** + Tú | Reclamar **$10/mes gratis de Gemini API**, activar **GPUs de Google Colab (200 CU/mes)**, GitHub automático y modelo low-token. |
| **Extra** | [**`EXTRA_GITHUB_AZURE_ESTUDIANTES.md`**](EXTRA_GITHUB_AZURE_ESTUDIANTES.md) | Tú (Día 0) + **T3 Code** (tras aprobación) | Solicitar **GitHub Student Pack** (tarda 2–7 días), activar **Azure for Students ($100/año)** y registrarlo en **T3 Code** y **Oracle** para voz, OCR, backups y cómputo `x86_64`. |
| **Recursos** | [**`plantillas/`**](plantillas/) | **T3 Code** | Plantillas listas para copiar: [`AGENTS.template.md`](plantillas/AGENTS.template.md), [`ESTADO.template.md`](plantillas/ESTADO.template.md), [`gitignore.template`](plantillas/gitignore.template) y [`deploy.sh`](plantillas/deploy.sh). |

---

## 3. Qué necesitas antes de empezar

- Un **Mac** (macOS) o **PC** (Windows 10/11 o Linux).
- Tu cuenta principal de **Google AI Pro** (`@gmail.com` titular del plan, para incluir también el crédito de $10/mes de API y las ~200 CU/mes de Colab).
- Una cuenta gratuita de **GitHub** (para guardar tus propios proyectos).
- Una tarjeta de débito/crédito válida para la verificación de identidad de **Oracle Cloud** (retención temporal de ~1 € que se devuelve; 0,00 €/mes en recursos Always Free).
- *(Opcional)* Si eres estudiante, tu **correo educativo o justificante de matrícula** para solicitar el **GitHub Student Pack + Azure for Students ($100/año sin tarjeta)** en [`EXTRA_GITHUB_AZURE_ESTUDIANTES.md`](EXTRA_GITHUB_AZURE_ESTUDIANTES.md).
