# Spendly API

Spring Boot em Kotlin (JVM 21), build com Gradle. Fonte central das regras de negócio. Deploy no Cloud Run.

```bash
docker compose up -d      # Postgres local
./gradlew bootRun         # http://localhost:8080
./gradlew build           # testes com Testcontainers
```

| Rota | Descrição |
|---|---|
| `GET /health` | Health público, inclui verificação do banco |
| `GET /v3/api-docs` | Contrato OpenAPI |
| `GET /swagger-ui.html` | Swagger UI |

Configuração só por variáveis de ambiente: `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`,
`DB_POOL_SIZE`, `PORT`, `CORS_ALLOWED_ORIGINS`. Perfis `local` (padrão), `test` e `prod`
(usado pela imagem Docker); detalhes em [docs/deploy.md](../../docs/deploy.md#ambientes-da-api). Migrações em `src/main/resources/db/migration` (Flyway).

## Estrutura de pacotes

Um pacote por feature em `src/main/kotlin/app/spendly/api`, com subpacotes por camada (`web`, `service`, `domain`, `repository`; `auth` também `token` e `event`). `config`, `error` e `email` ficam planos. `mcp` (ferramentas) e `oauth` (login do conector) seguem o [ADR 0047](../../docs/adr/0047-servidor-mcp-e-login-oauth.md). Detalhes no [ADR 0019](../../docs/adr/0019-pacotes-da-api-por-feature-e-camada.md).
