#!/usr/bin/env bash
# Gera os clientes Dart e TypeScript a partir de openapi.yaml.
set -euo pipefail
cd "$(dirname "$0")"

GENERATOR="npx --yes @openapitools/openapi-generator-cli@2"

$GENERATOR generate -i openapi.yaml -g dart-dio -o dart \
  --additional-properties=pubName=spendly_api,pubDescription="Cliente da API do Spendly"

$GENERATOR generate -i openapi.yaml -g typescript-fetch -o typescript \
  --additional-properties=npmName=@spendly/api-client,supportsES6=true
