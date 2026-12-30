# Spendly

**Sua vida financeira, mais organizada.**

Plataforma de finanças pessoais e de casal, com app mobile, versão web e uma API própria que
concentra as regras de negócio. Cada pessoa tem o perfil Pessoal e, quando há um casal vinculado,
o perfil Casal, e tudo o que é registrado vai para o perfil ativo.

## O que o Spendly faz

- Despesas com parcelas, formas de pagamento, cartões (fechamento e vencimento) e despesas fixas.
- Receitas, categorias com classificação 50/30/20, orçamento e limite mensal por categoria.
- Resumo mensal, planilha do mês, histórico mês a mês e gráficos.
- Metas, reserva de emergência e transferências entre contas e metas.
- Conta compartilhada do casal, convites, acerto entre os dois e avisos por FCM.
- Lembretes locais e importação de despesas das notificações do banco (Android).
- Servidor MCP para lançar e consultar finanças por IA, com login OAuth ([docs/mcp.md](docs/mcp.md)).

## Tecnologias

| Parte | Stack | Hospedagem |
|---|---|---|
| `apps/api` | Kotlin 2.5, Spring Boot 4.2, JVM 21, Gradle, Flyway | Google Cloud Run |
| Banco | PostgreSQL | Supabase (plano gratuito) |
| `apps/web` | React 19, TypeScript, Vite 8, Tailwind, Recharts | Cloudflare Pages |
| `apps/mobile` | Flutter 3.50 (Android) | APK pelo GitHub Actions |
| E-mails | Brevo | plano gratuito |

Orçamento zero: só serviços com plano gratuito.

## Estrutura

```
spendly/
├── apps/
│   ├── api/               API Spring Boot em Kotlin
│   ├── mobile/            App Flutter (APK Android)
│   └── web/               React + TypeScript
├── packages/
│   ├── api-contracts/     Contrato OpenAPI e clientes Dart/TS gerados
│   └── mascots-3d/        Scripts das imagens dos mascotes Penny e Max
├── scripts/backup/        Scripts do backup diário do banco
├── docs/                  Arquitetura, desenvolvimento, deploy, MCP, backup, infra e ADRs
├── .claude/               Agentes de revisão e skills por app
└── .github/workflows/     Pipelines
```

## Como rodar

Pré-requisitos e detalhes em [docs/development.md](docs/development.md).

```bash
# API (precisa de Docker para o Postgres local e os testes)
cd apps/api && docker compose up -d && ./gradlew bootRun

# Web
cd apps/web && npm ci && npm run dev

# Mobile
cd apps/mobile && flutter pub get && flutter run --dart-define=API_BASE_URL=<url da API>
```

## Como publicar

Cada app publica sozinho no merge na `main`, quando a sua pasta muda: API no Cloud Run, web no Cloudflare Pages e APK
como artefato do GitHub Actions. Também dá para rodar o workflow à mão (Actions, Run workflow). Os segredos, as
variáveis e o checklist de release estão em [docs/deploy.md](docs/deploy.md).

## Pipelines

| Workflow | Função |
|---|---|
| [`api.yml`](.github/workflows/api.yml) | Testes e deploy da API no Cloud Run |
| [`web.yml`](.github/workflows/web.yml) | Validação e deploy da web no Cloudflare Pages |
| [`mobile.yml`](.github/workflows/mobile.yml) | Validação e APK como artefato do workflow |
| [`pr-checks.yml`](.github/workflows/pr-checks.yml) | Valida o nome da branch do PR |
| [`supabase-keepalive.yml`](.github/workflows/supabase-keepalive.yml) | Ping no `/health` a cada 3 dias para o banco não pausar |
| [`backup-banco.yml`](.github/workflows/backup-banco.yml) | Backup diário do banco, criptografado ([docs/backup.md](docs/backup.md)) |
| [`backup-teste.yml`](.github/workflows/backup-teste.yml) | Prova que o backup restaura, com dados fictícios |
| [`cleanup-sessions.yml`](.github/workflows/cleanup-sessions.yml) | Limpeza semanal de sessões vencidas |
| [`reserve-yield.yml`](.github/workflows/reserve-yield.yml) | Lança o rendimento mensal das reservas |

Os workflows dos apps só rodam quando a pasta do app muda.

## Documentação

- [Guia rápido de uso](docs/guia-de-uso.md)
- [Arquitetura e decisões](docs/architecture.md)
- [Desenvolvimento local](docs/development.md)
- [Deploy, segredos e serviços](docs/deploy.md)
- [Servidor MCP](docs/mcp.md)
- [Backup do banco](docs/backup.md)
- [Google Cloud](docs/infra/google-cloud.md)
- [ADRs](docs/adr/README.md)
- [Guia para agentes de IA](CLAUDE.md)
