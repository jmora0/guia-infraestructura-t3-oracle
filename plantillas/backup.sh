#!/usr/bin/env bash
# Backup consistente y verificable del servidor Oracle.
# - Snapshots SQLite (WAL-safe vía sqlite3.Connection.backup()) para *.db, *.sqlite, *.sqlite3
# - Dump opcional de PostgreSQL (si PG_CONTAINER está definido)
# - Exclusión de bases vivas en el tar principal para evitar copias corruptas
# - Checksum SHA-256 + verificación en destino antes de borrar copias antiguas
# - Alerta JSON sanitizada opcional (nunca envía secretos ni logs crudos)
set -euo pipefail
umask 077

CONFIG_FILE="${ORACLE_BACKUP_CONFIG:-$HOME/.config/oracle-backup.env}"
if [[ -f "$CONFIG_FILE" ]]; then
  # shellcheck disable=SC1090
  source "$CONFIG_FILE"
fi

APPS_DIR="${APPS_DIR:-$HOME/apps}"
RCLONE_REMOTE="${RCLONE_REMOTE:-backups-crypt:oracle}"
RCLONE_CONFIG="${RCLONE_CONFIG:-}"
RETENTION_DAYS="${RETENTION_DAYS:-14}"
MIN_FREE_MB="${MIN_FREE_MB:-1024}"
PG_CONTAINER="${PG_CONTAINER:-}"
PG_USER="${PG_USER:-postgres}"
PG_DB="${PG_DB:-postgres}"
ALERT_WEBHOOK_URL="${ALERT_WEBHOOK_URL:-}"
LOCK_FILE="${BACKUP_LOCK_FILE:-/tmp/oracle-backup.lock}"

DRY_RUN=false
TEST_ALERT=false
LOCAL_DEST=""

usage() {
  echo "Uso: $0 [--dry-run] [--local-dest DIR] [--test-alert]" >&2
  exit 2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --local-dest)
      if [[ $# -lt 2 ]]; then
        echo "Error: --local-dest requiere un directorio." >&2
        exit 2
      fi
      LOCAL_DEST="$2"
      shift 2
      ;;
    --test-alert)
      TEST_ALERT=true
      shift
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

if [[ ! "$RETENTION_DAYS" =~ ^[0-9]+$ || "$RETENTION_DAYS" -lt 1 ]]; then
  echo "Error: RETENTION_DAYS debe ser un entero >= 1." >&2
  exit 2
fi

if [[ ! "$MIN_FREE_MB" =~ ^[0-9]+$ || "$MIN_FREE_MB" -lt 1 ]]; then
  echo "Error: MIN_FREE_MB debe ser un entero >= 1." >&2
  exit 2
fi

FECHA="$(date +"%Y-%m-%d_%H-%M-%S")"
HOST_NAME="$(hostname)"
CURRENT_STEP="inicio"
WORK_DIR=""

send_alert() {
  local event="$1"
  local rc="$2"
  if [[ -z "$ALERT_WEBHOOK_URL" ]]; then
    return 0
  fi
  local payload
  payload="$(EVENT="$event" HOST="$HOST_NAME" TS="$FECHA" STEP="$CURRENT_STEP" RC="$rc" python3 - <<'PY_EOF'
import json, os
print(json.dumps({
    "event": os.environ["EVENT"],
    "host": os.environ["HOST"],
    "timestamp": os.environ["TS"],
    "step": os.environ["STEP"],
    "exit_code": int(os.environ["RC"]),
}))
PY_EOF
)"
  curl -fsS --max-time 15 -H "Content-Type: application/json" -d "$payload" "$ALERT_WEBHOOK_URL" >/dev/null
}

if [[ "$TEST_ALERT" == "true" ]]; then
  CURRENT_STEP="test-alert"
  if [[ -z "$ALERT_WEBHOOK_URL" ]]; then
    echo "Error: ALERT_WEBHOOK_URL no está definida en el entorno ni en ${CONFIG_FILE}." >&2
    exit 1
  fi
  send_alert "backup_test_alert" 0
  echo "Alerta de prueba sanitizada enviada correctamente."
  exit 0
fi

exec 9>"$LOCK_FILE"
flock -n 9 || { echo "Error: ya hay un backup en ejecución (${LOCK_FILE})." >&2; exit 1; }

WORK_DIR="$(mktemp -d -t oracle-backup.XXXXXX)"

cleanup_and_notify() {
  local rc=$?
  set +e
  if [[ -n "$WORK_DIR" && -d "$WORK_DIR" ]]; then
    rm -rf "$WORK_DIR"
  fi
  if [[ "$rc" -ne 0 && "$DRY_RUN" != "true" ]]; then
    send_alert "backup_failed" "$rc" || echo "AVISO: no se pudo enviar la alerta de fallo." >&2
  fi
  exit "$rc"
}
trap cleanup_and_notify EXIT

CURRENT_STEP="validacion_previa"
if [[ ! -d "$APPS_DIR" ]]; then
  echo "Error: APPS_DIR no existe (${APPS_DIR})." >&2
  exit 1
fi

FREE_MB="$(df -Pm "$WORK_DIR" | awk 'NR==2 {print $4}')"
if [[ -z "$FREE_MB" || "$FREE_MB" -lt "$MIN_FREE_MB" ]]; then
  echo "Error: espacio libre insuficiente (${FREE_MB:-?} MB < ${MIN_FREE_MB} MB)." >&2
  exit 1
fi

if [[ "$DRY_RUN" == "true" ]]; then
  echo "[DRY-RUN] Backup Oracle (${FECHA})"
  echo "  APPS_DIR: ${APPS_DIR}"
  echo "  Destino: $([[ -n "$LOCAL_DEST" ]] && echo "local (${LOCAL_DEST})" || echo "rclone (${RCLONE_REMOTE})")"
  echo "  RETENTION_DAYS: ${RETENTION_DAYS}"
  echo "  Espacio libre en temporal: ${FREE_MB} MB (mínimo: ${MIN_FREE_MB} MB)"
  echo "  PostgreSQL: $([[ -n "$PG_CONTAINER" ]] && echo "activado (${PG_CONTAINER}/${PG_DB})" || echo "omitido")"
  echo "  Webhook alerta: $([[ -n "$ALERT_WEBHOOK_URL" ]] && echo "configurado" || echo "no configurado")"
  echo "  Bases SQLite detectadas:"
  find "$APPS_DIR" -path '*/_sqlite_snapshots' -prune -o -type f \( -name '*.db' -o -name '*.sqlite' -o -name '*.sqlite3' \) -print | sort
  exit 0
fi

# 1. Snapshots consistentes de SQLite
CURRENT_STEP="snapshots_sqlite"
SNAP_DIR="${WORK_DIR}/sqlite_snapshots"
mkdir -p "$SNAP_DIR"
APPS_DIR="$APPS_DIR" SNAP_DIR="$SNAP_DIR" python3 - <<'PY_EOF'
import os
import sqlite3

apps_dir = os.environ["APPS_DIR"]
snap_dir = os.environ["SNAP_DIR"]
exts = (".db", ".sqlite", ".sqlite3")

count = 0
for root, dirs, files in os.walk(apps_dir):
    dirs[:] = [d for d in dirs if d != "_sqlite_snapshots"]
    for name in sorted(files):
        if not name.endswith(exts):
            continue
        src_path = os.path.join(root, name)
        rel_path = os.path.relpath(src_path, apps_dir)
        dst_path = os.path.join(snap_dir, rel_path)
        os.makedirs(os.path.dirname(dst_path), exist_ok=True)
        src = sqlite3.connect(src_path, timeout=30.0)
        dst = sqlite3.connect(dst_path, timeout=30.0)
        try:
            src.backup(dst)
        finally:
            dst.close()
            src.close()
        count += 1
        print(f"Snapshot SQLite OK: {rel_path}")

print(f"Total SQLite respaldadas: {count}")
PY_EOF

# 2. Dump opcional de PostgreSQL
EXTRA_ITEMS=("sqlite_snapshots")
if [[ -n "$PG_CONTAINER" ]]; then
  CURRENT_STEP="pg_dump"
  echo "Volcando PostgreSQL desde contenedor '${PG_CONTAINER}'..."
  docker exec "$PG_CONTAINER" pg_dump -U "$PG_USER" -d "$PG_DB" > "${WORK_DIR}/pg_dump.sql"
  EXTRA_ITEMS+=("pg_dump.sql")
fi

# 3. Empaquetado sin bases SQLite vivas + inclusión separada de snapshots
CURRENT_STEP="empaquetado_tar"
ARCHIVE_NAME="backup_oracle_${FECHA}.tar.gz"
RAW_TAR="${WORK_DIR}/${ARCHIVE_NAME%.gz}"
ARCHIVE="${WORK_DIR}/${ARCHIVE_NAME}"
SHA_FILE="${ARCHIVE}.sha256"

APPS_PARENT="$(dirname "$APPS_DIR")"
APPS_BASE="$(basename "$APPS_DIR")"

tar_rc=0
tar -cf "$RAW_TAR" --warning=no-file-changed \
  --exclude='*.db' \
  --exclude='*.db-wal' \
  --exclude='*.db-shm' \
  --exclude='*.sqlite' \
  --exclude='*.sqlite3' \
  --exclude='*.sqlite-wal' \
  --exclude='*.sqlite-shm' \
  --exclude='*.sqlite3-wal' \
  --exclude='*.sqlite3-shm' \
  -C "$APPS_PARENT" "$APPS_BASE" || tar_rc=$?
if [[ "$tar_rc" -gt 1 ]]; then
  echo "Error: tar falló con código ${tar_rc}." >&2
  exit "$tar_rc"
fi

tar -rf "$RAW_TAR" -C "$WORK_DIR" "${EXTRA_ITEMS[@]}"
gzip -f "$RAW_TAR"

(cd "$WORK_DIR" && sha256sum "$ARCHIVE_NAME" > "${ARCHIVE_NAME}.sha256")
LOCAL_SIZE="$(wc -c < "$ARCHIVE" | tr -d ' ')"
echo "Archivo generado: ${ARCHIVE_NAME} (${LOCAL_SIZE} bytes)"

# 4. Subida y verificación estricta antes de purgar copias antiguas
if [[ -n "$LOCAL_DEST" ]]; then
  CURRENT_STEP="copia_local"
  mkdir -p "$LOCAL_DEST"
  cp -f "$ARCHIVE" "$SHA_FILE" "$LOCAL_DEST/"

  CURRENT_STEP="verificacion_local"
  REMOTE_SIZE="$(wc -c < "${LOCAL_DEST}/${ARCHIVE_NAME}" | tr -d ' ')"
  if [[ "$REMOTE_SIZE" != "$LOCAL_SIZE" ]]; then
    echo "Error: tamaño no coincide en destino local (${REMOTE_SIZE} != ${LOCAL_SIZE})." >&2
    exit 1
  fi
  EXPECTED_HASH="$(awk '{print $1}' "$SHA_FILE")"
  ACTUAL_HASH="$(sha256sum "${LOCAL_DEST}/${ARCHIVE_NAME}" | awk '{print $1}')"
  if [[ "$EXPECTED_HASH" != "$ACTUAL_HASH" ]]; then
    echo "Error: SHA-256 no coincide en destino local." >&2
    exit 1
  fi

  CURRENT_STEP="limpieza_local"
  find "$LOCAL_DEST" -maxdepth 1 -type f \
    \( -name 'backup_oracle_*.tar.gz' -o -name 'backup_oracle_*.tar.gz.sha256' \) \
    -mtime "+${RETENTION_DAYS}" -delete
else
  RCLONE_ARGS=()
  if [[ -n "$RCLONE_CONFIG" ]]; then
    RCLONE_ARGS+=(--config "$RCLONE_CONFIG")
  fi

  CURRENT_STEP="subida_rclone"
  rclone "${RCLONE_ARGS[@]}" copy "$ARCHIVE" "$RCLONE_REMOTE/"
  rclone "${RCLONE_ARGS[@]}" copy "$SHA_FILE" "$RCLONE_REMOTE/"

  CURRENT_STEP="verificacion_rclone"
  REMOTE_ENTRY="$(rclone "${RCLONE_ARGS[@]}" lsf --format "ps" "$RCLONE_REMOTE" --include "$ARCHIVE_NAME")"
  if [[ "$REMOTE_ENTRY" != "${ARCHIVE_NAME};${LOCAL_SIZE}" ]]; then
    echo "Error: verificación fallida en remoto para ${ARCHIVE_NAME} (obtenido: '${REMOTE_ENTRY}', esperado: '${ARCHIVE_NAME};${LOCAL_SIZE}')." >&2
    exit 1
  fi
  SHA_ENTRY="$(rclone "${RCLONE_ARGS[@]}" lsf "$RCLONE_REMOTE" --include "${ARCHIVE_NAME}.sha256")"
  if [[ "$SHA_ENTRY" != "${ARCHIVE_NAME}.sha256" ]]; then
    echo "Error: falta ${ARCHIVE_NAME}.sha256 en el destino remoto." >&2
    exit 1
  fi

  CURRENT_STEP="limpieza_rclone"
  rclone "${RCLONE_ARGS[@]}" delete "$RCLONE_REMOTE" \
    --min-age "${RETENTION_DAYS}d" \
    --include "backup_oracle_*.tar.gz" \
    --include "backup_oracle_*.tar.gz.sha256"
fi

CURRENT_STEP="completado"
echo "Backup completado y verificado correctamente: ${ARCHIVE_NAME}"
