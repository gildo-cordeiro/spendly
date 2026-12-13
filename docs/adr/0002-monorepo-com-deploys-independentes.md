# 0002. Monorepo com deploys independentes por app

- Status: Aceita
- Data: 2026-12-13

## Contexto

O Spendly tem três aplicações (mobile, web e API) que compartilham regras, contratos e
identidade visual. A spec pede que cada uma tenha build e deploy próprios, e que os
pipelines rodem só quando o diretório correspondente mudar.

## Decisão

Um único repositório com a estrutura:

```
apps/mobile            Flutter (Dart)
apps/web               React + TypeScript (Vite)
backend/api            Spring Boot (Java 21)
packages/api-contracts Contrato OpenAPI e clientes gerados (Dart/TS)
infrastructure/        Guias e scripts de infraestrutura
docs/                  Documentação e ADRs
.github/workflows/     Um workflow por app, com filtro de paths
```

Cada workflow usa `on.push.paths` / `on.pull_request.paths` para disparar só quando a sua
pasta (ou o contrato, quando aplicável) muda. Não há ferramenta de build de monorepo
(Nx, Turborepo, Melos): cada app usa a ferramenta nativa do seu ecossistema.

Ajustes em relação à estrutura sugerida na spec (seção 6.2):
- `packages/shared-types` não foi criado: os tipos compartilhados são gerados a partir do
  OpenAPI em `packages/api-contracts` (ver [docs/architecture.md](../architecture.md)).
- `packages/documentation` foi unificado em `docs/`.

## Alternativas consideradas

- Repositórios separados: mais atrito para mudanças que atravessam API e clientes.
- Nx/Turborepo/Melos: ganho pequeno com só três apps em linguagens diferentes.

## Consequências

- Um PR pode alterar API, contrato e clientes juntos.
- Mudanças em `packages/api-contracts/` disparam os workflows que dependem do contrato.
- Os workflows precisam ser mantidos um a um.
