# api-contracts

Contrato da API do Spendly e clientes gerados a partir dele.

| Arquivo | Origem |
|---|---|
| `openapi.yaml` | Gerado pela API (springdoc) no teste `OpenApiExportTest`. **Não edite à mão.** |
| `dart/` | Cliente Dart para `apps/mobile` (gerado por `generate.sh`, quando houver endpoints) |
| `typescript/` | Cliente TypeScript para `apps/web` (gerado por `generate.sh`, quando houver endpoints) |

## Fluxo

1. Altere ou crie endpoints em `backend/api`.
2. Rode `./mvnw verify` em `backend/api`: o `openapi.yaml` é regravado.
3. Rode `./generate.sh` aqui para regenerar os clientes.
4. Faça commit de tudo no mesmo PR. O CI do backend falha se o `openapi.yaml` commitado
   estiver diferente do gerado.

`generate.sh` usa o OpenAPI Generator via `npx` (precisa de Node e Java).
