# api-contracts

Contrato da API do Spendly e clientes gerados a partir dele.

| Arquivo | Origem |
|---|---|
| `openapi.yaml` | Gerado pela API (springdoc) no teste `OpenApiExportTest`. **Não edite à mão.** |
| `dart/` | Cliente Dart (`dart-dio` + `built_value`) para `apps/mobile`, gerado por `generate.sh`, incluindo os `.g.dart` do `build_runner` |
| `typescript/` | Cliente TypeScript (`typescript-fetch`) para `apps/web`, gerado e compilado em `dist/` por `generate.sh` |

## Fluxo

1. Altere ou crie endpoints em `backend/api`.
2. Rode `./mvnw verify` em `backend/api`: o `openapi.yaml` é regravado.
3. Rode `./generate.sh` aqui para regenerar os clientes.
4. Faça commit de tudo no mesmo PR. O CI do backend falha se o `openapi.yaml` commitado
   estiver diferente do gerado.

`generate.sh` usa o OpenAPI Generator via `npx` (precisa de Node, Java e Dart/Flutter). A versão
do gerador fica fixada em `openapitools.json` e as opções do cliente Dart em `generator-dart.yaml`.
