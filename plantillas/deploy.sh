#!/usr/bin/env bash
# Despliegue endurecido de una app local hacia oracle:~/apps/<app>/
# Usa tar sobre SSH (preserva .env* y data/ en remoto) con bloqueo, --wait y rollback.
set -euo pipefail

usage() {
  echo "Uso: $0 <app> [--dry-run] [--force] [--rollback] [--wait-timeout SEGUNDOS]" >&2
  exit 2
}

if [[ $# -lt 1 ]]; then
  usage
fi

APP="$1"
shift
DRY_RUN=false
FORCE=false
ROLLBACK=false
WAIT_TIMEOUT=120

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --force)
      FORCE=true
      shift
      ;;
    --rollback)
      ROLLBACK=true
      shift
      ;;
    --wait-timeout)
      if [[ $# -lt 2 ]]; then
        echo "Error: --wait-timeout requiere un número de segundos." >&2
        exit 2
      fi
      WAIT_TIMEOUT="$2"
      shift 2
      ;;
    -h|--help)
      usage
      ;;
    *)
      echo "Opción desconocida: $1" >&2
      usage
      ;;
  esac
done

# Validación estricta del identificador (evita traversal, espacios y metacaracteres shell)
if [[ ! "$APP" =~ ^[a-z0-9][a-z0-9._-]*$ ]]; then
  echo "Error: nombre de app inválido '${APP}'. Usa solo [a-z0-9._-], empezando por letra o número." >&2
  exit 2
fi

if [[ ! "$WAIT_TIMEOUT" =~ ^[0-9]+$ || "$WAIT_TIMEOUT" -le 0 ]]; then
  echo "Error: --wait-timeout debe ser un entero positivo (recibido: '${WAIT_TIMEOUT}')." >&2
  exit 2
fi

if [[ "$DRY_RUN" == "true" && "$ROLLBACK" == "true" ]]; then
  echo "Error: no puedes combinar --dry-run y --rollback." >&2
  exit 2
fi

PROTECTED_APPS=("caddy" "duckdns")
IS_PROTECTED=false
for protected in "${PROTECTED_APPS[@]}"; do
  if [[ "$APP" == "$protected" ]]; then
    IS_PROTECTED=true
    break
  fi
done

if [[ "$IS_PROTECTED" == "true" && "$FORCE" != "true" ]]; then
  echo "Bloqueado: '${APP}' es infraestructura crítica. Usa --force solo tras confirmación explícita." >&2
  exit 1
fi

if [[ "$ROLLBACK" == "true" ]]; then
  echo "Ejecutando rollback de '${APP}' en oracle:~/apps/${APP}/..."
  ssh oracle "APP='${APP}' WAIT_TIMEOUT='${WAIT_TIMEOUT}' bash -euo pipefail -c '
    exec 9>\"/tmp/deploy-\${APP}.lock\"
    flock -n 9 || { echo \"Error: hay otro despliegue activo para \${APP}.\" >&2; exit 1; }
    cd \"\$HOME/apps/\${APP}\"
    if [[ ! -f docker-compose.yml ]]; then
      echo \"Error: no existe docker-compose.yml en \$HOME/apps/\${APP}.\" >&2
      exit 1
    fi
    IMAGES=\"\$(docker compose config --images | sort -u)\"
    if [[ -z \"\$IMAGES\" ]]; then
      echo \"Error: no se encontraron imágenes en docker-compose.yml.\" >&2
      exit 1
    fi
    while IFS= read -r img; do
      [[ -z \"\$img\" ]] && continue
      base=\"\${img%@*}\"
      last=\"\${base##*/}\"
      if [[ \"\$last\" == *:* ]]; then
        repo=\"\${base%:*}\"
      else
        repo=\"\$base\"
      fi
      rollback_tag=\"\${repo}:rollback-prev\"
      if ! docker image inspect \"\$rollback_tag\" >/dev/null 2>&1; then
        echo \"Error: no existe imagen de rollback \${rollback_tag}.\" >&2
        exit 1
      fi
      docker tag \"\$rollback_tag\" \"\$img\"
      echo \"Restaurada: \${rollback_tag} -> \${img}\"
    done <<< \"\$IMAGES\"
    docker compose up -d --no-build --pull never --force-recreate --no-deps --wait --wait-timeout \"\$WAIT_TIMEOUT\"
    docker compose ps
  '"
  exit 0
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="${ROOT_DIR}/${APP}"

if [[ -L "$SRC_DIR" ]]; then
  echo "Error: '${SRC_DIR}' es un enlace simbólico; se rechaza por seguridad." >&2
  exit 1
fi

if [[ ! -d "$SRC_DIR" || ! -f "${SRC_DIR}/docker-compose.yml" ]]; then
  echo "Error: '${APP}' no es una app válida con docker-compose.yml en ${ROOT_DIR}" >&2
  exit 1
fi

# Preflight local (sin exponer valores de entorno)
if [[ -f "${SRC_DIR}/Dockerfile" && ! -f "${SRC_DIR}/.dockerignore" ]]; then
  echo "AVISO: '${APP}' tiene Dockerfile sin .dockerignore (copia plantillas/dockerignore.template)." >&2
fi

if [[ "$IS_PROTECTED" != "true" ]]; then
  EXPOSED_PORTS="$(awk '
    /^[[:space:]]*#/ { next }
    /^[[:space:]]*ports:[[:space:]]*$/ { in_ports=1; ports_indent=match($0,/[^ ]/); next }
    in_ports {
      if ($0 ~ /^[[:space:]]*$/) next
      cur=match($0,/[^ ]/)
      if (cur <= ports_indent) { in_ports=0; next }
      if ($0 ~ /^[[:space:]]*-/) {
        val=$0
        sub(/^[[:space:]]*-[[:space:]]*/, "", val)
        gsub(/^["'\'']|["'\'']$/, "", val)
        if (val !~ /^127\.0\.0\.1:/ && val !~ /^\[::1\]:/) {
          print val
        }
      }
    }
  ' "${SRC_DIR}/docker-compose.yml")"
  if [[ -n "$EXPOSED_PORTS" ]]; then
    echo "AVISO: '${APP}' publica puertos sin enlazar a 127.0.0.1:" >&2
    printf '  - %s\n' $EXPOSED_PORTS >&2
  fi
fi

if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
  docker compose -f "${SRC_DIR}/docker-compose.yml" config -q
else
  echo "Nota: Docker local no disponible; se omite la validación local de docker-compose.yml."
fi

TAR_EXCLUDES=(
  --exclude=".env"
  --exclude=".env.*"
  --exclude="data"
  --exclude="data/*"
  --exclude="outputs"
  --exclude="outputs/*"
  --exclude="renders"
  --exclude="renders/*"
  --exclude="busquedas"
  --exclude="busquedas/*"
  --exclude="*.db"
  --exclude="*.db-*"
  --exclude="*.sqlite"
  --exclude="*.sqlite*"
  --exclude="*.key"
  --exclude="*.pem"
  --exclude="*credentials*.json"
  --exclude="*service_account*.json"
  --exclude="__pycache__"
  --exclude="*.pyc"
  --exclude=".git"
  --exclude=".venv"
  --exclude="venv"
  --exclude="node_modules"
  --exclude=".DS_Store"
)

if [[ "$DRY_RUN" == "true" ]]; then
  echo "[DRY-RUN] Destino: oracle:~/apps/${APP}/"
  echo "[DRY-RUN] Archivos que se enviarían (sin secretos ni datos):"
  tar "${TAR_EXCLUDES[@]}" -cvf /dev/null -C "${SRC_DIR}" .
  exit 0
fi

COMMIT_SHA="unknown"
if command -v git >/dev/null 2>&1 && git -C "$ROOT_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  COMMIT_SHA="$(git -C "$ROOT_DIR" rev-parse --short HEAD 2>/dev/null || echo "unknown")"
fi
if [[ ! "$COMMIT_SHA" =~ ^[a-zA-Z0-9._-]+$ ]]; then
  COMMIT_SHA="unknown"
fi

echo "Desplegando '${APP}' (commit: ${COMMIT_SHA}) hacia oracle:~/apps/${APP}/..."
tar "${TAR_EXCLUDES[@]}" -czf - -C "${SRC_DIR}" . | ssh oracle "APP='${APP}' WAIT_TIMEOUT='${WAIT_TIMEOUT}' COMMIT_SHA='${COMMIT_SHA}' bash -euo pipefail -c '
  exec 9>\"/tmp/deploy-\${APP}.lock\"
  flock -n 9 || { echo \"Error: hay otro despliegue activo para \${APP}.\" >&2; exit 1; }
  APP_DIR=\"\$HOME/apps/\${APP}\"
  mkdir -p \"\$APP_DIR\"
  if [[ -f \"\$APP_DIR/docker-compose.yml\" ]]; then
    IMAGES=\"\$(cd \"\$APP_DIR\" && docker compose config --images 2>/dev/null | sort -u || true)\"
    while IFS= read -r img; do
      [[ -z \"\$img\" ]] && continue
      base=\"\${img%@*}\"
      last=\"\${base##*/}\"
      if [[ \"\$last\" == *:* ]]; then
        repo=\"\${base%:*}\"
      else
        repo=\"\$base\"
      fi
      if docker image inspect \"\$img\" >/dev/null 2>&1; then
        docker tag \"\$img\" \"\${repo}:rollback-prev\"
      fi
    done <<< \"\$IMAGES\"
  fi
  tar -xzf - -C \"\$APP_DIR/\"
  printf \"%s\n\" \"\$COMMIT_SHA\" > \"\$APP_DIR/.deploy-commit\"
  cd \"\$APP_DIR\"
  docker compose up -d --build --wait --wait-timeout \"\$WAIT_TIMEOUT\"
  docker compose ps
'"

echo "Despliegue completado."
echo "Nota: para revertir a la imagen previa usa: $0 ${APP} --rollback"
echo "Nota: tar no elimina en Oracle archivos borrados localmente; limpia código obsoleto manualmente si aplica."
