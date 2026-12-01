#!/usr/bin/env bash
# Despliegue seguro de una app local hacia oracle:~/apps/<app>/
# Usa tar sobre SSH (no requiere rsync en el servidor y preserva .env y data/).
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Uso: $0 <app> [--dry-run] [--force]" >&2
  exit 2
fi

APP="$1"
shift
DRY_RUN=false
FORCE=false

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --force)   FORCE=true ;;
    *) echo "Opción desconocida: $arg" >&2; exit 2 ;;
  esac
done

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="${ROOT_DIR}/${APP}"

if [[ ! -d "$SRC_DIR" || ! -f "${SRC_DIR}/docker-compose.yml" ]]; then
  echo "Error: '${APP}' no es una app válida con docker-compose.yml en ${ROOT_DIR}" >&2
  exit 1
fi

if [[ "$APP" == "caddy" || "$APP" == "duckdns" ]] && [[ "$FORCE" != "true" ]]; then
  echo "Bloqueado: '${APP}' es infraestructura crítica. Usa --force solo tras petición explícita." >&2
  exit 1
fi

TAR_EXCLUDES=(
  --exclude=".env"
  --exclude="data"
  --exclude="data/*"
  --exclude="__pycache__"
  --exclude="*.pyc"
  --exclude=".git"
  --exclude=".venv"
  --exclude=".DS_Store"
)

if [[ "$DRY_RUN" == "true" ]]; then
  echo "[DRY-RUN] Archivos que se enviarían de '${APP}' hacia oracle:~/apps/${APP}/:"
  tar "${TAR_EXCLUDES[@]}" -cvf /dev/null -C "${SRC_DIR}" .
  exit 0
fi

echo "Sincronizando '${APP}' hacia oracle:~/apps/${APP}/..."
tar "${TAR_EXCLUDES[@]}" -czf - -C "${SRC_DIR}" . | ssh oracle "mkdir -p ~/apps/${APP} && tar -xzf - -C ~/apps/${APP}/ && cd ~/apps/${APP} && docker compose up -d --build && docker compose ps"
