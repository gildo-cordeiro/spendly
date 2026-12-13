# Spendly API

Spring Boot (Java 21). Fonte central das regras de negócio. Deploy no Cloud Run.

```bash
docker compose up -d      # Postgres local
./mvnw spring-boot:run    # http://localhost:8080
./mvnw verify             # testes com Testcontainers
```

| Rota | Descrição |
|---|---|
| `GET /health` | Health público, inclui verificação do banco |
| `GET /v3/api-docs` | Contrato OpenAPI |
| `GET /swagger-ui.html` | Swagger UI |

Configuração por variáveis de ambiente: `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`,
`DB_POOL_SIZE`, `PORT`. Migrações em `src/main/resources/db/migration` (Flyway).
