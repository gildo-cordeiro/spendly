# Desenvolvimento local

## Pré-requisitos

| Ferramenta | Versão | Usada em |
|---|---|---|
| Java (JDK) | 21 | `apps/api` (Kotlin roda na JVM 21; o Gradle vem pelo wrapper) |
| Docker | recente | Postgres local e testes da API (Testcontainers) |
| Node.js | 22+ | `apps/web` |
| Flutter | 3.50.x (stable) | `apps/mobile` |
| Android SDK | via Android Studio | build do APK |

## API (`apps/api`)

```bash
cd apps/api
docker compose up -d          # Postgres local em localhost:5432 (spendly/spendly)
./gradlew bootRun             # API em http://localhost:8080
./gradlew build               # testes (sobe Postgres via Testcontainers)
```

- Health: http://localhost:8080/health
- Swagger UI: http://localhost:8080/swagger-ui.html (só nos perfis local e test; o perfil prod desliga a documentação)
- Migrações: `src/main/resources/db/migration/V<n>__descricao.sql`
- Perfil padrão: `local`. CORS aceita a web em `localhost:5173`; outra origem via `CORS_ALLOWED_ORIGINS`.

`./gradlew build` também regrava `packages/api-contracts/openapi.yaml`. Faça commit do arquivo se ele mudar.

## Web (`apps/web`)

```bash
cd apps/web
npm ci
npm run dev        # http://localhost:5173
npm run lint && npm run typecheck && npm test && npm run build
```

A web chama a API na própria origem (`/v1/...`); o Vite repassa para `http://localhost:8080`
(outra API: `API_PROXY_TARGET=https://... npm run dev`). Para testar o proxy do Cloudflare
Pages, rode `npx wrangler pages dev dist --binding API_ORIGIN=http://localhost:8080` depois do
build e inclua `http://localhost:8788` em `CORS_ALLOWED_ORIGINS` da API. A web fala com a API
só pelo cliente gerado `@spendly/api-client`, através de `src/api/apiClient.ts`, que traduz
erros em `ApiFailure` (ADR 0005).

## Mobile (`apps/mobile`)

```bash
cd apps/mobile
flutter pub get
flutter run                    # emulador ou dispositivo Android, API local em 10.0.2.2:8080
flutter run --dart-define=API_BASE_URL=https://spendly-api-1025715122868.southamerica-east1.run.app
flutter analyze && flutter test
flutter build apk --release --dart-define=API_BASE_URL=<url da API>
```

O app fala com a API só pelo cliente gerado em `packages/api-contracts/dart`, através de
`lib/core/api/api_client.dart`, que traduz erros em `ApiFailure` (ADR 0004).

## Responsividade e acessibilidade

Checagem usada na issue #50, útil antes de mexer em layout:

- **Web:** rode as telas em 320, 375, 768 e 1280 px, no claro e no escuro, e passe o `axe-core`
  (contraste, nomes de botões e campos). Nenhuma tela deve ter rolagem horizontal em 320 px.
- **Mobile:** rode a suíte com letra em 200% numa tela de 360 dp (`textScaleFactorTestValue = 2`
  e `physicalSize` de 720x1280 a 2x) carregando as fontes Inter e Sora de `assets/fonts`; sem
  isso o teste usa a fonte Ahem, bem mais larga, e acusa estouros que não existem. Alturas fixas
  que contêm texto devem acompanhar `MediaQuery.textScalerOf`.

## Fluxo de contribuição

1. Toda mudança parte de uma issue. Sem issue, crie uma.
2. Crie a branch a partir de `main` no padrão `<tipo>/<nº da issue>-<titulo-curto>`:
   - tipos: `feat`, `fix`, `chore`, `docs`, `refactor`, `test`, `ci`, `build`, `perf`, `style`, `revert`;
   - título curto em minúsculas, sem acento, separado por hífen;
   - ex.: `git switch -c feat/12-cadastro-despesa origin/main`.
3. Abra o PR para `main` e preencha o template (`Closes #12`, resumo, apps afetados, como
   testar, checklist).
4. O workflow `pr-checks` valida o nome da branch; os workflows de cada app rodam conforme os
   `paths` tocados.

Para renomear uma branch fora do padrão antes de abrir o PR:

```bash
git branch -m feat/12-cadastro-despesa
git push -u origin feat/12-cadastro-despesa
```
