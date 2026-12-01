# Tutorial Completo — Cómo Funciona T3 Code, Proyectos, Agentes y Buenas Prácticas

> **Lee esta guía nada más terminar la Fase 1.** Te da el mapa mental completo para entender qué hace T3 Code por debajo, cómo organizar tus proyectos y cómo usar agentes y subagentes de forma profesional sin malgastar cuota.

---

## 1. ¿Por qué usar T3 Code con Antigravity?

No hace falta complicarse con la arquitectura interna:
- **T3 Code** es tu centro de mando único (gestiona tus carpetas de proyectos, hilos, terminal, archivos y cuotas) conectado directamente a tu cuenta **Google AI Pro** a través de **Antigravity**.
- **Por qué es mejor este sistema:** está **soportado oficialmente bajo los términos actuales**, te da una **configuración mucho más completa y estable** (proyectos aislados, control de cuotas, subagentes, terminal integrada y conexión directa por SSH a tu servidor) y evita el caos de copiar y pegar código desde el navegador.
- **Nivel de esfuerzo del modelo:** deja el modelo principal en **`medium` por defecto** (cubre el 90 % del trabajo con excelente calidad y conserva tu cuota). Sube a `high` solo en depuraciones muy complejas.

---

## 2. Cómo organizar tu carpeta de proyectos (Mac / PC) e Hilos

### Un único directorio raíz para todo tu conocimiento
Aunque trabajes en tu Mac (o Windows/Linux) sin un servidor físico en casa, la regla más importante es **elegir una única carpeta raíz limpia** —por ejemplo `~/proyectos/` (o la ruta que tú elijas)— donde viva **todo el código y conocimiento de tus proyectos**, respaldado en repositorios privados de GitHub:

```text
~/proyectos/                        ← Tu carpeta raíz elegida
├── infraestructura-local/          ← Gestión de tu Mac/PC (T3 Code, SSH, CLI, esta guía, .env.shared)
├── servidor-oracle/                ← Gestión de tu servidor Oracle (apps web, bots, deploy.sh, Caddy)
└── <otros-proyectos-locales>/      ← Proyectos independientes que no necesiten vivir en Oracle
```

- **Separación recomendada en 2 proyectos base desde el principio:**
  1. **`infraestructura-local`:** documenta y gestiona tu Mac/PC (herramientas, configuración de T3 Code, Tailscale, `gh`, `colab`, notas de entorno).
  2. **`servidor-oracle`:** gestiona tu servidor gratuito en Oracle Cloud y todas las **aplicaciones web** o bots que despliegues en `https://miservidor.duckdns.org/...`.
- **Cómo añadir cada proyecto en T3 Code:** pulsa **Add Project** y selecciona su carpeta (o desde terminal: `t3 project add ~/proyectos/servidor-oracle`).

### Cómo usar los Hilos (Threads) correctamente
Piensa en cada hilo como una **mesa de trabajo con memoria**:
- **Abre 1 hilo nuevo por cada tarea, funcionalidad o app distinta.**
- **¿Por qué?** Cada vez que envías un mensaje, la IA relee el historial del hilo. Un hilo de 80 mensajes mezclando 5 temas distintos consume muchísimos más tokens y hace que la IA se confunda.
- Si un hilo se alarga mucho en una misma tarea grande, usa el comando `/compact` para resumir el contexto o cierra la tarea actualizando `ESTADO.md` y abre un hilo limpio.

---

## 3. Modos de Trabajo y Comandos Útiles

Dentro de T3 Code puedes elegir cómo quieres que actúe el agente:

- **Modo `Default` (recomendado para el día a día):** la IA analiza tu petición y ejecuta directamente los cambios y comandos necesarios, preguntándote solo si falta una decisión importante.
- **Modo `Plan` (recomendado antes de cambios grandes):** la IA **no modifica nada todavía**; investiga el código y te presenta un plan paso a paso para que lo revises y apruebes antes de tocar nada.
- **Comandos de chat útiles (slash commands):**
  - `/plan` → pedir planificación cuidada antes de ejecutar.
  - `/compact` → compactar el historial cuando un hilo es largo.
  - `/grill-me` → hacer que la IA te entreviste brevemente para cerrar decisiones de diseño antes de programar.

---

## 4. Cómo Funcionan los Agentes y Subagentes (y cuándo usarlos)

T3 Code permite que tu agente principal lance **subagentes** (agentes ayudantes que trabajan en paralelo en su propio contexto limpio y le devuelven un resumen al agente principal).

### Tipos habituales de subagentes
- **Investigador (`research`):** solo lectura. Sirve para rastrear muchos archivos o documentación sin llenar de "ruido" el hilo principal.
- **Subagente ejecutor / delegado:** recibe una tarea cerrada y trabaja de forma independiente (incluso en una rama/worktree aislada si se le pide).

### Regla de oro: cuándo SÍ y cuándo NO delegar
| Situación | ¿Usar subagente? | Por qué |
| :--- | :---: | :--- |
| Leer 2–3 archivos, editar una función o lanzar 1–2 comandos | **NO** | Arrancar un subagente tiene un coste fijo de tokens; hacerlo directo en el hilo principal es más rápido y barato. |
| Implementar un módulo completo e independiente con especificación clara | **SÍ** | Mantiene limpio el hilo principal y permite avanzar en paralelo. |
| Auditar/investigar 15+ archivos de un repo grande para encontrar un patrón | **SÍ** | El subagente absorbe toda la lectura pesada y solo devuelve las conclusiones compactas. |
| Revisar cambios críticos desde una perspectiva fresca (auditoría de seguridad) | **SÍ** | Evita el "sesgo" del hilo que escribió el código. |

*(En tus `AGENTS.md` —ver Fase 4— ya dejamos documentada esta regla para que la IA no abuse de subagentes ni queme cuota innecesariamente.)*

---

## 5. Cómo Hablarle a T3 Code para Obtener Resultados de Nivel Senior

No hace falta saber programar para dirigir bien a T3 Code, pero sí seguir 4 hábitos sencillos:

1. **Pídele que te explique qué va haciendo:** si estás aprendiendo (por ejemplo al montar tu servidor Oracle), dile al inicio del hilo: *"Hazlo tú automáticamente, pero antes de cada bloque importante explícame en 2 líneas qué vas a hacer y por qué."*
2. **Define siempre el "criterio de hecho":** en lugar de *"hazme una web de tareas"*, di *"hazme una web de tareas con login simple, base de datos SQLite y verifica que arranca en Docker y responde HTTP 200"*.
3. **Empieza por `ESTADO.md`:** al abrir un hilo nuevo en un proyecto que ya existe, la IA leerá `AGENTS.md` y `ESTADO.md` y sabrá al instante en qué punto lo dejasteis ayer.
4. **Revisa las pruebas que ejecuta:** acostúmbrate a que T3 Code verifique siempre su propio trabajo (un `curl`, un test, un `docker compose ps`, un `git status`) antes de dar una tarea por terminada.

---

## 6. Control de Cuotas (`Usage → Limits`)

Tu cuenta **Google AI Pro** funciona con ventanas de uso (ventana móvil de **5 horas** y ventana **semanal**).

- En T3 Code puedes pulsar **`Cmd+U`** (macOS) o **`Ctrl+U`** (Windows/Linux) → **`Limits`** para consultar tu consumo.
- **Extra avanzado (opcional):** T3 Code permite añadir fuentes HTTP locales (`usageLimitSources` en `~/.t3/userdata/settings.json`) para ver en ese mismo panel, sin gastar tokens:
  1. Tu cuota exacta de **Antigravity** (consultando `agy -p "/usage" --output-format json` con caché de 3 minutos).
  2. Tu saldo en vivo de **Compute Units de Google Colab GPU** (consultando `colab usage` con caché de 3 minutos).
  - Si más adelante quieres activarlo, pídele a T3 Code que te monte un pequeño servicio local en `127.0.0.1` siguiendo el esquema `HttpQuotaResponse` de T3 Code.

---

## 7. Siguiente paso

Ahora que ya dominas cómo funciona T3 Code, vuelve a tu proyecto `infraestructura-local` (o abre `servidor-oracle`) y dile a T3 Code que continúe con [`FASE_2_SERVIDOR_ORACLE_GRATIS.md`](FASE_2_SERVIDOR_ORACLE_GRATIS.md).
