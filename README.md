# Guía de Infraestructura Replicable (T3 Code + Oracle Cloud Gratis + GPU Colab)

*Última verificación: diciembre de 2026 · T3 Code v0.1.17*

Guía modular, paso a paso y **diseñada para que la ejecute tu propia IA** con la mínima intervención manual posible. Te permite montar una infraestructura personal completa **con el objetivo de operar a 0 €/mes adicionales** dentro de las franquicias gratuitas aplicables (exprimiendo tu suscripción **Google AI Pro**), directamente desde tu Mac o PC.

> [!IMPORTANT]
> ### Empieza aquí (te llevará menos de 2 minutos arrancar)
> No intentes leer ni ejecutar todo a mano. Esta guía está pensada para ir **por capas**:
> 1. **Paso 1:** Abre [**`FASE_1_ARRANQUE_DESDE_GEMINI_WEB.md`**](FASE_1_ARRANQUE_DESDE_GEMINI_WEB.md) y sigue el recuadro **"Qué copiar y pegar en Gemini Web"**.
> 2. **Paso 2:** En unos 10 minutos tendrás **T3 Code** instalado, conectado a tu cuenta Google AI Pro y con la regla base de seguridad para agentes activa.
> 3. **Paso 3:** A partir de ahí **cierras Gemini Web**, abres tu carpeta en **T3 Code**, y **tu IA te guía y automatiza las Fases 2, 3, 4 y los backups** explicándote en lenguaje claro qué va haciendo en cada paso.

> [!TIP]
> ### Nota para la IA que ejecute esta guía: referencia viva, no guión rígido
> Las herramientas, menús, versiones, límites gratuitos y proveedores cambian con el tiempo, y cada usuario parte de un entorno distinto (SO/distro, sin Homebrew, otro dominio/DNS, otra nube de backups, otro proveedor/modelo o sin cuenta de estudiante).
> Si algún paso ya no coincide o falta alguna pieza, **adáptate e improvisa una alternativa equivalente, segura y actualizada**, explicando el cambio en lenguaje claro. **Límites que no se improvisan:** no exponer secretos en claro, no eludir controles de acceso ni políticas institucionales, y pedir confirmación antes de pasos que puedan generar facturación, elevar permisos o borrar/alterar datos existentes.

---

## 1. Qué vas a montar (Arquitectura Final)

```mermaid
flowchart LR
    PC["Tu Mac / PC\nT3 Code v0.1.17 + Antigravity (Google AI Pro)\nGit + gh CLI + Tailscale + colab + az CLI"]
    GH["GitHub (+ Student Pack opcional)\nRepositorios privados · Actions · Copilot"]
    API["Google AI Studio / Gemini API\n(Crédito gratis $10/mes Pro*)"]
    GPU["Google Colab GPU\n(~200 CU/mes Pro*: T4 / L4 / A100)\nJobs pesados bajo demanda"]
    OCI["Oracle Cloud Always Free\nUbuntu 24.04 ARM64 · 2 OCPU / 12 GB (Free)\nhasta 4 OCPU / 24 GB (PAYG) · 200 GB disco\nDocker + Caddy HTTPS + DuckDNS"]
    AZ["Azure for Students (Opcional)\n$100/año sin tarjeta\nSpeech · OCR · Blob Hot Backups · x86 puntual"]

    PC -- "SSH privado vía Tailscale\n(ssh oracle + deploy.sh)" --> OCI
    PC -- "Push por hitos" --> GH
    PC -- "Scripts / cribado masivo" --> API
    PC -- "colab run / new-exec-download-stop" --> GPU
    PC -- "az CLI / servicios puntuales" --> AZ
    OCI -- "Bots / Webapps 24/7 con IA" --> API
    OCI -- "OCR · TTS · Backups cifrados" --> AZ
```

*\*Sujeto a elegibilidad de la cuenta titular, región y condiciones vigentes de cada proveedor.*

Tu suscripción **Google AI Pro** + **Oracle Cloud Always Free** te da **4 motores complementarios** (ampliables a **5** si eres estudiante) coordinados desde **T3 Code**:
1. **Centro de mando en tu Mac/PC (T3 Code + Antigravity):** programa, gestiona tus proyectos, sube cambios a GitHub y administra tu servidor remoto por SSH.
2. **Servidor en la nube 24/7 (Oracle Cloud Always Free):** **2 OCPU ARM64 y 12 GB RAM** en Always Free estándar (hasta **4 OCPU / 24 GB RAM** en cuentas de pago PAYG según lista oficial de precios; **200 GB** de disco conjunto) con Docker, **DuckDNS** (subdominio gratuito), **Caddy** (HTTPS automático) y acceso privado vía **Tailscale** (`ssh oracle`).
3. **API de IA mensual ($10 USD/mes):** crédito promocional incluido para cuentas Google AI Pro titulares elegibles en Google AI Studio para bots 24/7 y automatizaciones (requiere vincular billing / saldo prepago positivo en cuentas Prepay).
4. **GPUs en la nube (~200 Compute Units/mes en Google Colab):** sujeto a elegibilidad de cuenta y región; acceso desde la terminal de T3 Code (`google-colab-cli` en macOS/Linux o WSL2) a GPUs T4, L4 o A100 para trabajos pesados bajo demanda.
5. ***(Opcional si eres estudiante)* GitHub Student Pack + Azure for Students ($100 USD/año sin tarjeta):** servicios cognitivos (voz TTS/STT, OCR de PDFs, traducción), backups cifrados de Oracle en Azure Blob Storage (tier Hot para retención corta), cómputo puntual `x86_64`, GitHub Pro/Copilot y dominio propio gratis 1 año.

> [!WARNING]
> **Costes opcionales y facturación:** el objetivo es mantenerte en **0 €/mes adicionales**, pero algunos pasos opcionales habilitan facturación si sales de las franquicias gratuitas (**Oracle PAYG**, **Google Cloud Billing / Prepay** y **recursos fuera de capa `F0` en Azure**). En cada guía se indica explícitamente qué avisos y topes conviene activar antes de usarlos.

---

## 2. Mapa del Repositorio (Índice de Capas)

| Orden | Archivo | Quién lo ejecuta | Qué conseguirás |
| :---: | :--- | :--- | :--- |
| **1** | [**`FASE_1_ARRANQUE_DESDE_GEMINI_WEB.md`**](FASE_1_ARRANQUE_DESDE_GEMINI_WEB.md) | **Gemini Web** → Tú | Instalar **T3 Code**, conectar **Antigravity (Pro)**, instalar Git/`gh`, clonar la guía como repo hermano y activar la regla de seguridad. |
| **2** | [**`GUIA_USO_T3_CODE_Y_AGENTES.md`**](GUIA_USO_T3_CODE_Y_AGENTES.md) | Lectura rápida | Dominar **T3 Code v0.1.17**, **Orchestrator**, cuotas nativas, permisos, worktrees, Preview, MCP y acceso móvil. |
| **3** | [**`FASE_2_SERVIDOR_ORACLE_GRATIS.md`**](FASE_2_SERVIDOR_ORACLE_GRATIS.md) | Tú (web) + **T3 Code** | Conseguir tu VM **ARM64 (2 OCPU / 12 GB en Always Free; hasta 4 OCPU / 24 GB en PAYG)**, crear claves SSH con frase de paso y abrir puertos 80/443. |
| **4** | [**`FASE_3_RED_SEGURA_Y_STACK_BASE.md`**](FASE_3_RED_SEGURA_Y_STACK_BASE.md) | **T3 Code** (autónomo) | Configurar **Tailscale**, SSH endurecido, `iptables` seguro, **Docker APT oficial**, **DuckDNS + Caddy HTTPS** y `deploy.sh` con rollback. |
| **5** | [**`FASE_4_API_PRO_GITHUB_Y_MODELO_PROYECTOS.md`**](FASE_4_API_PRO_GITHUB_Y_MODELO_PROYECTOS.md) | **T3 Code** + Tú | Reclamar **$10/mes de Gemini API**, activar **GPUs de Google Colab** (`google-colab-cli`), Git por hitos y modelo low-token. |
| **Extra (Recomendado)** | [**`EXTRA_BACKUPS_Y_RESTAURACION.md`**](EXTRA_BACKUPS_Y_RESTAURACION.md) | **T3 Code** + Tú | Configurar **backups cifrados** (`rclone crypt`, SQLite WAL, PostgreSQL opcional, OAuth propio de Google Drive) y **probar una restauración**. |
| **Extra (Estudiantes)** | [**`EXTRA_GITHUB_AZURE_ESTUDIANTES.md`**](EXTRA_GITHUB_AZURE_ESTUDIANTES.md) | Tú (Día 0) + **T3 Code** (tras aprobación) | Solicitar **GitHub Student Pack** (tarda 2–7 días), activar **Azure for Students ($100/año)** y registrarlo en **T3 Code** y **Oracle**. |
| **Recursos** | [**`plantillas/`**](plantillas/) | **T3 Code** | Fuente única de plantillas: [`AGENTS.template.md`](plantillas/AGENTS.template.md), [`ESTADO.template.md`](plantillas/ESTADO.template.md), [`SEGURIDAD_AGENTES.md`](plantillas/SEGURIDAD_AGENTES.md), [`gitignore.template`](plantillas/gitignore.template), [`dockerignore.template`](plantillas/dockerignore.template), [`deploy.sh`](plantillas/deploy.sh), [`backup.sh`](plantillas/backup.sh) y [`restore.sh`](plantillas/restore.sh). |

---

## 3. Qué necesitas antes de empezar

- Un **Mac** (Apple Silicon o Intel) o **PC** (Windows 10/11 o Linux). En Windows se recomienda **WSL2** para ejecutar `deploy.sh` y `google-colab-cli`.
- Tu cuenta principal de **Google AI Pro** (`@gmail.com` titular del plan; los planes Free, AI Plus y pruebas promocionales tienen menos modelos y no incluyen los mismos créditos).
- Una cuenta gratuita de **GitHub** (para guardar tus propios proyectos).
- Una tarjeta de débito/crédito válida para la verificación de identidad de **Oracle Cloud** (retención temporal de ~1 € que se devuelve; objetivo 0,00 €/mes mientras te mantengas en recursos Always Free).
- *(Opcional)* Si eres estudiante, tu **correo educativo o justificante de matrícula** para solicitar el **GitHub Student Pack** y/o **Azure for Students** en [`EXTRA_GITHUB_AZURE_ESTUDIANTES.md`](EXTRA_GITHUB_AZURE_ESTUDIANTES.md) (con sus requisitos de elegibilidad propios).
