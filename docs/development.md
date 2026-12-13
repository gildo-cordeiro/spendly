# Desenvolvimento local

## Pré-requisitos

| Ferramenta | Versão | Usada em |
|---|---|---|
| Java (JDK) | 21 | `backend/api` |
| Docker | recente | Postgres local e testes da API (Testcontainers) |
| Node.js | 22+ | `apps/web` |
| Flutter | 3.50.x (stable) | `apps/mobile` |
| Android SDK | via Android Studio | build do APK |

## API (`backend/api`)

```bash
cd backend/api
docker compose up -d          # Postgres local em localhost:5432 (spendly/spendly)
./mvnw spring-boot:run        # API em http://localhost:8080
./mvnw verify                 # testes (sobe Postgres via Testcontainers)
```

- Health: http://localhost:8080/health
- Swagger UI: http://localhost:8080/swagger-ui.html
- Migrações: `src/main/resources/db/migration/V<n>__descricao.sql`
- Perfil padrão: `local`. CORS aceita a web em `localhost:5173`; outra origem via `CORS_ALLOWED_ORIGINS`.

`./mvnw verify` também regrava `packages/api-contracts/openapi.yaml`. Faça commit do arquivo se ele mudar.

## Web (`apps/web`)

```bash
cd apps/web
npm ci
npm run dev        # http://localhost:5173
npm run lint && npm run typecheck && npm test && npm run build
```

## Mobile (`apps/mobile`)

```bash
cd apps/mobile
flutter pub get
flutter run                    # emulador ou dispositivo Android
flutter analyze && flutter test
flutter build apk --release
```
