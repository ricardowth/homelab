#!/usr/bin/env bash
# Manda um aviso para o telemóvel pelo Home Assistant. O endereço do webhook fica em /etc/homelab/aviso.url;
# sem esse ficheiro não faz nada. Nunca falha: um aviso que não sai não pode estragar um deploy nem um backup.
#
# Uso: avisar.sh <app> <título> <mensagem>
set -uo pipefail

FICHEIRO=${AVISO_FICHEIRO:-/etc/homelab/aviso.url}
[[ -r $FICHEIRO ]] || exit 0
url=$(tr -d '[:space:]' < "$FICHEIRO")
[[ -n $url ]] || exit 0

corpo=$(node -e 'const [app, titulo, mensagem] = process.argv.slice(1); console.log(JSON.stringify({ app, titulo, mensagem }))' "$1" "$2" "$3") || exit 0
# O endereço vai pelo stdin, para o id do webhook não aparecer na lista de processos
printf 'url = "%s"\n' "$url" |
  curl -fsS -m 10 --retry 2 -o /dev/null -K - -H 'Content-Type: application/json' --data-raw "$corpo" 2>/dev/null ||
  echo "[$1] não consegui avisar o Home Assistant"
exit 0
