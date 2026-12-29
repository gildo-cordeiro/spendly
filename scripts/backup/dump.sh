#!/usr/bin/env bash
# Gera o dump do schema public, criptografado com a chave pública age, em $1.
# Entradas por ambiente: DB_URL (JDBC), DB_USERNAME, DB_PASSWORD, BACKUP_AGE_PUBLIC_KEY.
# O dump nunca toca o disco sem criptografia: pg_dump escreve direto no age.
set -euo pipefail

out="${1:?uso: dump.sh <arquivo.dump.age>}"
: "${DB_URL:?}" "${DB_USERNAME:?}" "${DB_PASSWORD:?}" "${BACKUP_AGE_PUBLIC_KEY:?}"

case "$BACKUP_AGE_PUBLIC_KEY" in
  age1*) ;;
  *) echo "BACKUP_AGE_PUBLIC_KEY deve ser uma chave pública age (age1...)." >&2; exit 1 ;;
esac

jdbc="${DB_URL#jdbc:postgresql://}"
hostport="${jdbc%%/*}"
dbname="${jdbc#*/}"
dbname="${dbname%%\?*}"
host="${hostport%%:*}"
port="5432"
[[ "$hostport" == *:* ]] && port="${hostport##*:}"

export PGPASSWORD="$DB_PASSWORD" PGSSLMODE="${PGSSLMODE:-require}"

server_major="$(psql -h "$host" -p "$port" -U "$DB_USERNAME" -d "$dbname" -Atc 'show server_version_num' | cut -c1-2)"
client_major="$(pg_dump --version | sed -E 's/[^0-9]*([0-9]+).*/\1/')"
if (( client_major < server_major )); then
  echo "pg_dump $client_major é mais antigo que o servidor $server_major." >&2
  exit 1
fi

pg_dump -h "$host" -p "$port" -U "$DB_USERNAME" -d "$dbname" \
  --schema=public --format=custom --no-owner --no-privileges \
  | age -r "$BACKUP_AGE_PUBLIC_KEY" -o "$out"

[[ -s "$out" ]] || { echo "Backup vazio." >&2; exit 1; }
echo "Backup gerado: $(stat -c %s "$out") bytes."
