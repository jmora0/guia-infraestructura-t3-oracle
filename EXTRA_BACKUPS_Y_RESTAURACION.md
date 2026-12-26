# Extra (Recomendado) — Backups Cifrados y Prueba de Restauración en Oracle

*Última verificación: diciembre de 2026 · T3 Code v0.1.17*

> **Por qué este módulo es esencial:** un servidor gratuito sin copias externas verificadas es un punto único de fallo. Un borrado accidental, una actualización fallida, una corrupción SQLite o la reclamación por inactividad en Always Free pueden hacerte perder meses de datos.

---

## Prompt para configurarlo desde T3 Code

```text
Lee `../guia-infraestructura-t3-oracle/EXTRA_BACKUPS_Y_RESTAURACION.md` y ayúdame a configurar backups cifrados automáticos en mi servidor Oracle usando `plantillas/backup.sh` y `plantillas/restore.sh`.
- No me pidas contraseñas ni tokens en claro por el chat: indícame qué comandos ejecutar en privado (por ejemplo `ssh -t oracle "rclone config"` o `nano ~/.config/oracle-backup.env`).
- Si no uso Google Drive, algún menú de `rclone`/nube ha cambiado o quiero otro destino compatible, adáptate con una alternativa equivalente y cifrada explicándome el ajuste (sin exponer secretos y consultándome antes si puede implicar coste).
- Antes de darlo por terminado, ejecuta una copia real y verifica una restauración aislada en `/tmp/prueba-restore` comprobando SHA-256 y `PRAGMA integrity_check` en SQLite.
```

---

## 1. Principios de un backup realmente seguro

1. **Cifrado antes de salir del servidor (`rclone crypt`):** un `.tar.gz` sin cifrar contiene archivos `.env`, claves de apps y datos personales. Usa siempre un remoto `crypt` de `rclone` para que el almacenamiento en la nube solo vea ficheros cifrados.
2. **Guarda las contraseñas de `rclone crypt` fuera de Oracle:** si pierdes el servidor y no tienes la *password* y la *salt* en tu gestor de contraseñas, no podrás descifrar tus copias.
3. **Snapshots consistentes:** nunca copies una base SQLite en caliente con un simple `tar` ni los archivos internos de un PostgreSQL vivo. [`plantillas/backup.sh`](plantillas/backup.sh) usa `sqlite3.Connection.backup()` (excluyendo las bases vivas del tar principal) y `pg_dump` opcional para PostgreSQL.
4. **Verificar antes de borrar copias viejas:** solo purga backups antiguos (con filtro estricto de nombre) tras confirmar que el archivo y su `.sha256` están íntegros en destino.
5. **Un backup sin prueba de restauración no es un backup:** termina siempre ejecutando [`plantillas/restore.sh`](plantillas/restore.sh) en una carpeta temporal.

---

## 2. Instalar `rclone` y configurar el remoto cifrado

En Oracle:
```bash
ssh oracle "curl -fsSL https://rclone.org/install.sh | sudo bash && rclone version"
```

### Elegir destino en la nube
- **Google Drive — Aviso importante 2026:**
  `rclone` está retirando su `client_id` OAuth compartido (y suele dar `403 rate_limit_exceeded`). Crea tu **propio cliente OAuth gratuito** en Google Cloud Console:
  1. Proyecto nuevo → *APIs y servicios → Biblioteca → Google Drive API → Habilitar*.
  2. *Pantalla de consentimiento OAuth* → tipo *Externo* → añade tu correo y **pásala a «En producción»** *(si la dejas en modo «Testing», el refresh token caduca cada 7 días)*.
  3. *Credenciales → ID de cliente OAuth → Aplicación de escritorio* (copia `client_id` y `client_secret` sin pegarlos en el chat).
  4. Para autorizar en Oracle sin navegador, abre un túnel SSH desde tu PC (`ssh -L 53682:127.0.0.1:53682 oracle`) y ejecuta `rclone config` en esa sesión (o ejecuta `rclone authorize "drive"` en tu PC con tu `client_id` y `client_secret`).
- **OneDrive:** funciona directamente con `rclone config` (también mediante túnel SSH o `rclone authorize "onedrive"`).
- **Azure Blob Storage (opcional si tienes Azure for Students):** elige el **tier `Hot`** si usas retención corta (< 30 días), ya que el tier `Cool` cobra penalización por borrado anticipado antes de 30 días.

### Paso A — Configurar remoto base y remoto cifrado (`crypt`)
Ejecuta de forma interactiva (las credenciales no quedan en el historial de shell ni en el chat):
```bash
ssh -t oracle "rclone config"
```
1. Crea el remoto base (ejemplo: `nube-base`, tipo `drive`, `onedrive` o `azureblob`).
2. Crea un segundo remoto llamado **`backups-crypt`** de tipo **`crypt`**:
   - `remote`: `nube-base:oracle-backups-cifrados`
   - `filename_encryption`: `standard` (o `obfuscate`)
   - Genera una **contraseña fuerte** y una **salt** y guárdalas inmediatamente en tu gestor de contraseñas.

### Paso B — Probar lectura, escritura y borrado real (no solo `rclone lsd`)
```bash
ssh oracle '
  echo "prueba-backup" | rclone rcat backups-crypt:oracle/_probe.txt
  test "$(rclone cat backups-crypt:oracle/_probe.txt)" = "prueba-backup"
  rclone deletefile backups-crypt:oracle/_probe.txt
  echo "OK: escritura, lectura y borrado cifrados verificados."
'
```

---

## 3. Instalar `backup.sh` y `restore.sh` en Oracle

Copia ambos scripts desde [`plantillas/`](plantillas/) al servidor (por ejemplo a `~/scripts/`):
```bash
scp ../guia-infraestructura-t3-oracle/plantillas/backup.sh \
    ../guia-infraestructura-t3-oracle/plantillas/restore.sh \
    oracle:~/scripts/
ssh oracle "chmod 700 ~/scripts/backup.sh ~/scripts/restore.sh"
```

Crea la configuración privada en Oracle (`chmod 600`):
```bash
ssh -t oracle 'mkdir -p ~/.config && umask 077 && cat > ~/.config/oracle-backup.env <<EOF
APPS_DIR="$HOME/apps"
RCLONE_REMOTE="backups-crypt:oracle"
RETENTION_DAYS=14
MIN_FREE_MB=1024
# Opcional si usas PostgreSQL en un contenedor:
# PG_CONTAINER="mi-postgres"
# PG_USER="postgres"
# PG_DB="postgres"
# Opcional: webhook HTTPS que recibe JSON sanitizado (evento, host, paso, exit_code) en fallo:
# ALERT_WEBHOOK_URL=""
EOF
chmod 600 ~/.config/oracle-backup.env'
```

*(Si configuras `ALERT_WEBHOOK_URL`, pruébalo con `ssh oracle "~/scripts/backup.sh --test-alert"`.)*

---

## 4. Ejecutar primera copia y programar `cron` diario

1. **Ensayo sin escribir nada (`--dry-run`):**
   ```bash
   ssh oracle "~/scripts/backup.sh --dry-run"
   ```
2. **Primera copia real cifrada:**
   ```bash
   ssh oracle "~/scripts/backup.sh"
   ```
3. **Programar ejecución diaria (03:00):**
   Añade esta línea con `crontab -e` en Oracle (sin sobrescribir tareas existentes):
   ```cron
   0 3 * * * /bin/bash -lc '$HOME/scripts/backup.sh >> $HOME/backup_oracle.log 2>&1'
   ```
   *(Recuerda rotar o limpiar `backup_oracle.log` ocasionalmente, o revisarlo en tus tareas de mantenimiento.)*

---

## 5. Prueba obligatoria de restauración aislada

Antes de dar por completada la configuración, **verifica que realmente puedes restaurar**:

```bash
ssh oracle '
  rm -rf /tmp/prueba-restore
  ~/scripts/restore.sh --from-remote backups-crypt:oracle --latest /tmp/prueba-restore
  rm -rf /tmp/prueba-restore
'
```

El script descarga la última copia cifrada, comprueba el **SHA-256**, extrae el archivo en un directorio limpio (sin tocar `~/apps/`), ejecuta **`PRAGMA integrity_check`** sobre cada base SQLite respaldada y muestra qué carpetas están listas para recuperar.

---

## Criterio de salida
- [ ] Remoto `rclone crypt` operativo y verificado (escritura, lectura y borrado).
- [ ] Contraseñas de `rclone crypt` guardadas **fuera** del servidor Oracle.
- [ ] En Google Drive, cliente OAuth propio creado y pantalla de consentimiento en **«En producción»**.
- [ ] `backup.sh` ejecutado con éxito y programado en `cron`.
- [ ] `restore.sh --from-remote ... --latest` ejecutado con **SHA-256 y SQLite OK**.
