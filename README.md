# Spendly

**Sua vida financeira, mais organizada.**

Plataforma de organização financeira pessoal e compartilhada (para uma pessoa ou um
casal), com app mobile, versão web e uma API própria que concentra as regras de negócio.

> Status: Fase 1 (fundação). Ainda sem funcionalidades de produto.

## Estrutura

```
spendly/
├── apps/
│   ├── mobile/            App Flutter (APK Android)
│   └── web/               React + TypeScript (Cloudflare Pages)
├── backend/
│   └── api/               Spring Boot, Java 21 (Cloud Run + Postgres/Supabase)
├── packages/
│   └── api-contracts/     Contrato OpenAPI e clientes Dart/TS gerados
├── infrastructure/
│   └── google-cloud/      Setup do Cloud Run e Workload Identity Federation
├── docs/                  Arquitetura, desenvolvimento, deploy e ADRs
├── .claude/agents/        Agentes de revisão (um por app)
└── .github/workflows/     Um workflow por app + keep-alive do banco
```

## Pipelines

| App | Workflow | Entrega |
|---|---|---|
| Mobile | [`mobile.yml`](.github/workflows/mobile.yml) | APK como artefato do workflow |
| Web | [`web.yml`](.github/workflows/web.yml) | Deploy no Cloudflare Pages |
| API | [`backend.yml`](.github/workflows/backend.yml) | Deploy no Cloud Run |
| Banco | [`supabase-keepalive.yml`](.github/workflows/supabase-keepalive.yml) | Ping no `/health` a cada 3 dias |

Cada workflow só roda quando a pasta do app muda. Todos os serviços usados têm plano gratuito.

## Documentação

- [Arquitetura e decisões](docs/architecture.md)
- [Desenvolvimento local](docs/development.md)
- [Deploy, segredos e serviços](docs/deploy.md)
- [ADRs](docs/adr/README.md)
- [Guia para agentes de IA](CLAUDE.md)
