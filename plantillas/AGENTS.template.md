# AGENTS.md — <Nombre del Proyecto>

## 1. Qué es este proyecto y qué leer al empezar
Breve descripción en 2 líneas de lo que hace este proyecto.
- Al iniciar cualquier hilo, lee `ESTADO.md` (mantenlo siempre por debajo de ~100 líneas).
- Lee `docs/ARQUITECTURA.md` solo si la tarea toca infraestructura o diseño global.

## 2. Entorno y Comandos Clave
- Entorno Python: `.venv/bin/python` (nunca instalar paquetes globalmente).
- Despliegue (si aplica a Oracle): `./scripts/deploy.sh <app> [--dry-run]`.
- Variables y API keys: `.env` local (ignorado por Git) o `~/.config/mi-infra/.env.shared` (`chmod 600`).
- **Recursos cloud disponibles:** Oracle Always Free (`ssh oracle`, 24/7 ARM64), Gemini API Pro ($10/mes), Colab GPU (~200 CU/mes). *(Si activaste GitHub Student Pack + Azure for Students, añade aquí: Azure `az` CLI activo con $100/año para Speech TTS/STT, Document Intelligence OCR, Translator, Blob Storage backups y cómputo puntual `x86_64`; nunca dejar VMs 24/7 en Azure.)*

## 3. Invariantes y Eficiencia de Tokens
- **Modo uso vs. diseño:** en tareas rutinarias trabaja solo sobre los datos de entrada/salida sin alterar `scripts/` ni la arquitectura base salvo petición explícita.
- **Ahorro de tokens:** usa `rg`/`grep` antes de leer archivos largos; no vuelques salidas extensas por terminal; no inspecciones carpetas ignoradas (`data/`, `outputs/`, `busquedas/`) salvo petición explícita.
- **Delegación con cabeza:** no lances subagentes para micro-tareas (leer pocos archivos, editar una función o ejecutar 1–2 comandos); resérvalos para bloques grandes e independientes.
- **Seguridad y Git automático:** al cerrar un **hito verificado**, actualiza `ESTADO.md`, comprueba con `git status` que no hay `.env`, claves ni datos privados, y ejecuta `git add`, `git commit` y `git push` automáticamente.
