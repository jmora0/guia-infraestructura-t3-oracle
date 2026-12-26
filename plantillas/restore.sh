#!/usr/bin/env bash
# Restauración y verificación aislada de backups generados por backup.sh.
# Nunca sobrescribe ~/apps/ en caliente: extrae siempre en un directorio nuevo o vacío.
set -euo pipefail
umask 077

FROM_REMOTE=""
RCLONE_CONFIG=""

usage() {
  echo "Uso: $0 [--from-remote <remote>] [--rclone-config <ruta>] <archivo.tar.gz | --latest> <directorio-destino>" >&2
  exit 2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --from-remote)
      if [[ $# -lt 2 ]]; then
        echo "Error: --from-remote requiere un remoto rclone." >&2
        exit 2
      fi
      FROM_REMOTE="$2"
      shift 2
      ;;
    --rclone-config)
      if [[ $# -lt 2 ]]; then
        echo "Error: --rclone-config requiere una ruta." >&2
        exit 2
      fi
      RCLONE_CONFIG="$2"
      shift 2
      ;;
    -h|--help)
      usage
      ;;
    --)
      shift
      break
      ;;
    -*)
      if [[ "$1" == "--latest" ]]; then
        break
      fi
      echo "Opción desconocida: $1" >&2
      usage
      ;;
    *)
      break
      ;;
  esac
done

if [[ $# -ne 2 ]]; then
  usage
fi

TARGET_ARCHIVE="$1"
DEST_DIR="$2"

if [[ -e "$DEST_DIR" ]]; then
  if [[ ! -d "$DEST_DIR" ]]; then
    echo "Error: '${DEST_DIR}' existe y no es un directorio." >&2
    exit 1
  fi
  if [[ -n "$(ls -A "$DEST_DIR")" ]]; then
    echo "Error: '${DEST_DIR}' no está vacío. Usa una ruta nueva o vacía para restaurar de forma aislada." >&2
    exit 1
  fi
fi

WORK_DIR=""
cleanup() {
  if [[ -n "$WORK_DIR" && -d "$WORK_DIR" ]]; then
    rm -rf "$WORK_DIR"
  fi
}
trap cleanup EXIT

ARCHIVE_PATH=""
SHA_PATH=""

if [[ -n "$FROM_REMOTE" ]]; then
  WORK_DIR="$(mktemp -d -t oracle-restore.XXXXXX)"
  RCLONE_ARGS=()
  if [[ -n "$RCLONE_CONFIG" ]]; then
    RCLONE_ARGS+=(--config "$RCLONE_CONFIG")
  fi

  if [[ "$TARGET_ARCHIVE" == "--latest" ]]; then
    ARCHIVE_NAME="$(rclone "${RCLONE_ARGS[@]}" lsf "$FROM_REMOTE" --include "backup_oracle_*.tar.gz" | sort | tail -n 1)"
    if [[ -z "$ARCHIVE_NAME" ]]; then
      echo "Error: no se encontraron backups en '${FROM_REMOTE}'." >&2
      exit 1
    fi
  else
    ARCHIVE_NAME="$(basename "$TARGET_ARCHIVE")"
  fi

  echo "Descargando '${ARCHIVE_NAME}' desde '${FROM_REMOTE}'..."
  rclone "${RCLONE_ARGS[@]}" copy "${FROM_REMOTE}/${ARCHIVE_NAME}" "$WORK_DIR/"
  ARCHIVE_PATH="${WORK_DIR}/${ARCHIVE_NAME}"

  HAS_SHA="$(rclone "${RCLONE_ARGS[@]}" lsf "$FROM_REMOTE" --include "${ARCHIVE_NAME}.sha256")"
  if [[ "$HAS_SHA" == "${ARCHIVE_NAME}.sha256" ]]; then
    rclone "${RCLONE_ARGS[@]}" copy "${FROM_REMOTE}/${ARCHIVE_NAME}.sha256" "$WORK_DIR/"
    SHA_PATH="${ARCHIVE_PATH}.sha256"
  fi
else
  if [[ "$TARGET_ARCHIVE" == "--latest" ]]; then
    echo "Error: --latest solo puede usarse junto con --from-remote." >&2
    exit 2
  fi
  if [[ ! -f "$TARGET_ARCHIVE" ]]; then
    echo "Error: no existe el archivo '${TARGET_ARCHIVE}'." >&2
    exit 1
  fi
  ARCHIVE_PATH="$TARGET_ARCHIVE"
  if [[ -f "${ARCHIVE_PATH}.sha256" ]]; then
    SHA_PATH="${ARCHIVE_PATH}.sha256"
  fi
fi

if [[ -n "$SHA_PATH" ]]; then
  EXPECTED_HASH="$(awk '{print $1}' "$SHA_PATH")"
  ACTUAL_HASH="$(sha256sum "$ARCHIVE_PATH" | awk '{print $1}')"
  if [[ "$EXPECTED_HASH" != "$ACTUAL_HASH" ]]; then
    echo "Error: fallo de integridad SHA-256 (${ACTUAL_HASH} != ${EXPECTED_HASH})." >&2
    exit 1
  fi
  echo "Integridad SHA-256 verificada OK."
else
  echo "AVISO: no se encontró archivo .sha256 acompañante; se omite la verificación de checksum." >&2
fi

mkdir -p "$DEST_DIR"
tar -xzf "$ARCHIVE_PATH" -C "$DEST_DIR"
echo "Backup extraído en: ${DEST_DIR}"

SQLITE_OK=0
if [[ -d "${DEST_DIR}/sqlite_snapshots" ]]; then
  SQLITE_OK="$(SNAP_DIR="${DEST_DIR}/sqlite_snapshots" python3 - <<'PY_EOF'
import os
import sqlite3
import sys

snap_dir = os.environ["SNAP_DIR"]
exts = (".db", ".sqlite", ".sqlite3")
checked = 0

for root, _, files in os.walk(snap_dir):
    for name in sorted(files):
        if not name.endswith(exts):
            continue
        db_path = os.path.join(root, name)
        rel_path = os.path.relpath(db_path, snap_dir)
        con = sqlite3.connect(f"file:{db_path}?mode=ro", uri=True)
        try:
            rows = [r[0] for r in con.execute("PRAGMA integrity_check;").fetchall()]
        finally:
            con.close()
        if rows != ["ok"]:
            print(f"ERROR integridad SQLite en {rel_path}: {rows}", file=sys.stderr)
            sys.exit(1)
        checked += 1
        print(f"SQLite integrity_check OK: {rel_path}", file=sys.stderr)

print(checked)
PY_EOF
)"
fi

echo ""
echo "=== Resumen de restauración ==="
echo "Destino: ${DEST_DIR}"
echo "Bases SQLite verificadas (OK): ${SQLITE_OK}"
if [[ -f "${DEST_DIR}/pg_dump.sql" ]]; then
  echo "Dump PostgreSQL presente: ${DEST_DIR}/pg_dump.sql"
fi
if [[ -d "${DEST_DIR}/apps" ]]; then
  echo "Carpetas en apps/:"
  find "${DEST_DIR}/apps" -mindepth 1 -maxdepth 1 -type d | sort | sed 's/^/  - /'
fi
echo ""
echo "Para recuperar una app concreta:"
echo "  1. Revisa los archivos restaurados en ${DEST_DIR}/apps/<app>/ y ${DEST_DIR}/sqlite_snapshots/<app>/."
echo "  2. Detén solo esa app en Oracle (cd ~/apps/<app> && docker compose stop)."
echo "  3. Copia manualmente los archivos necesarios y sus bases SQLite, ajusta permisos y arranca de nuevo."
