#!/usr/bin/env bash
# Copia os backups da app para o Google Drive (pelo timer <app>-backup.timer) e avisa no telemóvel se falhar.
#
# Uso: backup.sh /opt/homelab/apps/<app>.conf
set -euo pipefail

# shellcheck source=/dev/null
source "${1:?Uso: backup.sh <app>.conf}"

if ! rclone copy "$BACKUP_DIR" "$RCLONE_DEST"; then
  "$(dirname "$(readlink -f "$0")")/avisar.sh" "$APP" "Backup falhou: $APP" \
    "A cópia para o Google Drive falhou. Volta a tentar daqui a 6 horas. Ver: journalctl -u $APP-backup"
  exit 1
fi
