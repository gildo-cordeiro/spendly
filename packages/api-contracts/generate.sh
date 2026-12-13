#!/usr/bin/env bash
# Gera os clientes Dart e TypeScript a partir de openapi.yaml.
# A versão do OpenAPI Generator fica fixada em openapitools.json.
set -euo pipefail
cd "$(dirname "$0")"

GENERATOR="npx --yes @openapitools/openapi-generator-cli@2"

# O gerador não apaga arquivos de modelos que saíram do contrato.
rm -rf dart/lib dart/doc typescript/src typescript/docs typescript/dist

$GENERATOR generate -i openapi.yaml -g dart-dio -o dart -c generator-dart.yaml

# O dart-dio usa built_value: os arquivos .g.dart saem do build_runner e também são versionados.
(cd dart && dart pub get && dart run build_runner build --delete-conflicting-outputs)

$GENERATOR generate -i openapi.yaml -g typescript-fetch -o typescript \
  --additional-properties=npmName=@spendly/api-client,supportsES6=true

# O código gerado usa recursos que o tsconfig estrito da web recusa (parameter properties);
# por isso a web consome o JS compilado em dist/, também versionado.
# Sem o "prepare", o npm ci da web não recompila dist/ com o tsc que houver na máquina.
(cd typescript \
  && npx --yes -p typescript@5.9.3 tsc \
  && npx --yes -p typescript@5.9.3 tsc -p tsconfig.esm.json \
  && npm pkg delete scripts.prepare)
