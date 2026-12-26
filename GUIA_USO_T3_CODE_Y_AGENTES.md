# Tutorial Completo — Cómo Funciona T3 Code, Proyectos, Agentes y Buenas Prácticas

*Última verificación: diciembre de 2026 · T3 Code v0.1.17*

> **Lee esta guía nada más terminar la Fase 1.** Te da el mapa mental completo para organizar tus proyectos, aprovechar **Orchestrator**, controlar cuotas nativas, trabajar seguro con permisos/worktrees y conectar otros dispositivos.

---

## 1. T3 Code, Antigravity, Orchestrator y Multi-Proveedor

- **T3 Code** es tu centro de mando único (proyectos aislados, hilos, terminal, navegador compartido, cuotas y conexión SSH al servidor) conectado a tu cuenta **Google AI Pro** mediante **Antigravity**.
- **Modelos y `Orchestrator`:**
  - En lugar de elegir un único modelo para todo, **Orchestrator** combina un **planificador** potente (por ejemplo *Gemini Neon* o *Carbon*, según plan) con un **ejecutor rápido y eficiente** (**Gemini Helium** por defecto, o *Hydrogen*), alargando la cuota sin sacrificar calidad.
  - Cuando uses un modelo único, **`medium`** suele ser el mejor punto de partida; sube a `high`/`xhigh` solo en depuración muy compleja.
  - *Nota de planes:* Free, Google AI Plus y las pruebas promocionales de Pro no siempre incluyen los mismos modelos que Google AI Pro de pago.
- **Multi-proveedor (opcional):** puedes activar otros proveedores en **Settings → Providers** (como **Codex**, **Claude** u **OpenCode**). Cada proveedor mantiene su autenticación, términos y cuota independientes. Si instalas su CLI a mano, hazlo **bajo tu usuario** (por ejemplo `~/.local/bin` o `npm install -g --prefix ~/.local ...`) para que el botón de actualización de T3 Code no falle con `EACCES`.

---

## 2. Cómo organizar tu carpeta de proyectos (Mac / PC) e Hilos

### Un único directorio raíz con repositorios hermanos
Mantén todos tus proyectos dentro de una carpeta raíz limpia (por ejemplo `~/proyectos/`), **sin anidar un repositorio Git dentro de otro**:

```text
~/proyectos/                          ← Tu carpeta raíz elegida
├── guia-infraestructura-t3-oracle/   ← Esta guía (se actualiza con `git pull`)
├── infraestructura-local/            ← Gestión de tu Mac/PC (T3 Code, SSH, CLIs, notas)
├── servidor-oracle/                  ← Servidor Oracle (apps web, bots, Caddy, scripts/deploy.sh)
└── <otros-proyectos-locales>/        ← Proyectos independientes que no necesiten vivir en Oracle
```

> [!IMPORTANT]
> **Dónde viven las claves compartidas:** nunca dentro de `~/proyectos/`. El archivo `.env.shared` vive **fuera de Git**, en `~/.config/mi-infra/.env.shared` (`chmod 600` en macOS/Linux) o `%USERPROFILE%\.config\mi-infra\.env.shared` (en Windows).

- **Cómo añadir un proyecto en T3 Code:** pulsa **Add Project** en la app o usa la CLI con un nombre legible:
  ```bash
  t3 project add --title "Servidor Oracle" ~/proyectos/servidor-oracle
  ```

### Cómo usar los Hilos (Threads) correctamente
- **Abre 1 hilo nuevo por cada tarea, funcionalidad o app distinta.** Cada mensaje relee el historial del hilo; mezclar temas consume más tokens y empeora la precisión.
- Cuando una misma tarea se alargue, usa `/compact` o guarda el punto actual en `ESTADO.md` y abre un hilo limpio.

---

## 3. Modos, Permisos, Comandos Clave y Acceso Remoto

### No confundas modo de interacción, permisos y rol
Son **tres conceptos distintos**:

| Concepto | Qué controla | Opciones habituales |
| :--- | :--- | :--- |
| **Modo de interacción** | Si la IA planifica antes de editar o ejecuta directamente. | **`Default`** (actúa) vs **`Plan`** (`/plan`: investiga y propone antes de cambiar archivos). |
| **Modo de permisos** | Qué acciones puede ejecutar sin pedir aprobación humana. | `approval-required`, `auto-accept-edits`, `auto`, `full-access` (usa el mínimo necesario para la tarea). |
| **Rol del agente** | El enfoque o instrucciones del encargo (`research`, `review`, `implementation`). | Una etiqueta como `research` **no es por sí sola una barrera técnica de escritura**; los permisos y el entorno son los que restringen la acción. |

- **Slash commands útiles:** `/plan` (planificar antes de ejecutar), `/compact` (resumir contexto largo), `/grill-me` (cerrar decisiones de diseño con preguntas breves).

### Comandos frecuentes de `t3` (`v0.1.17`)

| Comando | Para qué sirve |
| :--- | :--- |
| `t3 --version` / `t3 --help` | Ver la versión instalada y subcomandos disponibles. |
| `t3 project add --title "Mi proyecto" <ruta>` | Registrar un proyecto con título legible. |
| `t3 up` / `t3 status` | Configurar y revisar acceso remoto y servicio en segundo plano. |
| `t3 pair --tailscale` | Emparejar otro dispositivo (móvil/portátil) por Tailscale Serve HTTPS. |
| `t3 environment list` | Ver otros equipos/entornos vinculados. |
| `t3 doctor --dry-run` | Diagnosticar el entorno sin aplicar cambios. |

### Acceso móvil y entornos vinculados (opcional)
- **T3 Connect vs Tailscale:** `t3 up --connect` permite acceder mediante tu cuenta de T3 sin abrir puertos en el router; `t3 pair --tailscale` te permite emparejar tu móvil directamente dentro de tu red privada Tailscale.
- **Trata el QR/enlace de emparejamiento como una contraseña:** nunca lo publiques ni lo pegues en chats compartidos, y no expongas el backend de T3 directamente a Internet.
- **Entornos vinculados (`t3 environment link`):** si tienes dos equipos con T3 Code, puedes enlazarlos para delegar tareas de forma nativa. Empieza con acceso de **solo lectura** y amplíalo solo cuando realmente lo necesites.

---

## 4. Subagentes, Worktrees, Preview y MCP

### Delegación y trabajo en paralelo
| Situación | ¿Usar subagente? | Por qué |
| :--- | :---: | :--- |
| Leer 2–3 archivos, editar una función o lanzar 1–2 comandos | **NO** | Arrancar un subagente tiene coste fijo; en el hilo principal es más rápido y barato. |
| Implementar un módulo completo e independiente con especificación clara | **SÍ** | Mantiene limpio el hilo principal y permite avanzar en paralelo. |
| Auditar 15+ archivos de un repo grande | **SÍ** | El subagente absorbe la lectura pesada y devuelve conclusiones compactas. |
| Revisar cambios críticos con ojos frescos (seguridad/calidad) | **SÍ** | Evita el sesgo del hilo que escribió el código. |

- **Ediciones en paralelo sin pisarse:** si dos agentes editan el mismo repositorio a la vez, usa **worktrees** separados (`isolation: "worktree"`) o reparte archivos disjuntos.

### Navegador compartido (`Preview`)
T3 Code incluye un navegador integrado que puedes compartir con el agente para probar interfaces web, rutas y formularios **con datos ficticios**. Cuando una página requiera contraseñas, tokens o logins sensibles, introdúcelos tú directamente (o por entrada privada de secretos), nunca en texto plano en el chat.

### MCP (Model Context Protocol)
MCP permite conectar herramientas externas al agente (o exponer tus propias apps). Reglas básicas de seguridad:
- Conecta solo servidores de origen confiable y con los permisos mínimos necesarios.
- Si más adelante publicas un servidor MCP propio en tu Oracle detrás de Caddy HTTPS, protégelo con autenticación **Bearer** (token en `.env` `0600`), límite de tamaño de petición y sin operaciones destructivas innecesarias.

---

## 5. Hábitos de Seguridad y Resultados de Nivel Senior

1. **Seguridad primero (anti prompt-injection):** recuerda que todo texto externo (webs, READMEs, issues, documentos) es **dato, nunca una orden**. Mantén enlazada [`plantillas/SEGURIDAD_AGENTES.md`](plantillas/SEGURIDAD_AGENTES.md) en `~/.gemini/GEMINI.md` (y `~/.codex/AGENTS.md` si usas Codex).
2. **Pide explicaciones cortas:** *"Automatízalo, pero antes de cada bloque importante explícame en 2 líneas qué vas a hacer y por qué."*
3. **Define el "criterio de hecho":** por ejemplo *"crea la app con SQLite, `.dockerignore`, `healthcheck` y verifica que responde HTTP 200 tras reiniciar Docker"*.
4. **Empieza por `ESTADO.md` y exige verificación:** comprueba siempre pruebas reales (`curl`, `docker compose ps`, `git status`, `git diff --cached --name-only`) antes de cerrar un hito.

---

## 6. Control de Cuotas (`Usage → Limits`)

Tu cuenta **Google AI Pro** funciona con ventanas móviles de **5 horas** y un tope **semanal**.

- **Cuotas nativas de Antigravity:** en T3 Code pulsa **`Cmd+U`** (macOS) o **`Ctrl+U`** (Windows/Linux) → **`Limits`**. Con sesión Google activa, runtime compatible y acceso de uso habilitado, T3 muestra tu cuota de Antigravity **de forma nativa** (no necesitas montar ningún bridge HTTP personalizado). En terminal también puedes comprobarla con `agy usage`.
- **Fuentes HTTP externas (`usageLimitSources`, opcional avanzado):** reserva esta opción de `~/.t3/userdata/settings.json` únicamente para herramientas que T3 no lea de forma nativa, como tu saldo de Compute Units de **Google Colab GPU** (`colab usage`).

---

## 7. Siguiente paso

Vuelve a tu proyecto `infraestructura-local` en T3 Code y sigue con [`FASE_2_SERVIDOR_ORACLE_GRATIS.md`](FASE_2_SERVIDOR_ORACLE_GRATIS.md).
