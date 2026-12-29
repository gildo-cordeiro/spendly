#!/usr/bin/env bash
# Restaura um backup (.dump.age) em um banco VAZIO e separado do de produção.
# Uso: restore.sh <backup.dump.age> <chave-privada.txt> <url-postgres-destino>
# A URL de destino é libpq (postgresql://usuario:senha@host:5432/banco).
set -euo pipefail

backup="${1:?uso: restore.sh <backup.dump.age> <chave-privada> <url-destino>}"
key="${2:?}"
target="${3:?}"

if [[ "$target" == *supabase.co* || "$target" == *supabase.com* ]]; then
  echo "Destino parece o Supabase de produção. Restaure em um banco separado." >&2
  exit 1
fi

existing="$(psql "$target" -Atc "select count(*) from information_schema.tables where table_schema = 'public'")"
if [[ "$existing" != "0" ]]; then
  echo "O banco de destino não está vazio ($existing tabelas em public)." >&2
  exit 1
fi

age -d -i "$key" "$backup" | pg_restore --clean --if-exists --no-owner --no-privileges --exit-on-error -d "$target"
echo "Restauração concluída."
