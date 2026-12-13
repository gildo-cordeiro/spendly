# 0005. Usar o cliente TypeScript gerado, compilado, na web

- Status: Aceita
- Data: 2026-12-13

## Contexto

A web precisa falar com a API sem tipos ou `fetch` de negócio escritos à mão e com o mesmo
tratamento de erros do [ADR 0003](0003-convencoes-do-contrato-da-api.md). O código do
`typescript-fetch` usa parameter properties e imports que o `tsconfig` estrito da web recusa
(`erasableSyntaxOnly`, `verbatimModuleSyntax`, `noUnusedParameters`).

## Decisão

- O cliente é gerado com `typescript-fetch` em `packages/api-contracts/typescript` e compilado
  pelo `generate.sh` (TypeScript 5.9.3, versão fixa) em `dist/` (CommonJS, ESM e `.d.ts`). O
  `dist/` é versionado, como os `.g.dart` do cliente Dart
  ([ADR 0004](0004-cliente-da-api-no-app-mobile.md)). O script tira o `prepare` do
  `package.json` gerado, para o `npm ci` da web não recompilar o pacote.
- A web depende do pacote por caminho (`"@spendly/api-client": "file:..."`) e importa só o JS
  compilado; o código-fonte gerado fica fora do typecheck da web.
- `src/api/apiClient.ts` exporta a `Configuration` compartilhada, com a URL de
  `VITE_API_BASE_URL` (padrão `http://localhost:8080`), e `callApi`, que converte qualquer erro
  em `ApiError` com um `ApiFailure`: `network`, `unauthorized`, `forbidden`, `validation`
  (erros por campo e do formulário), `request` (com o `code`) e `server`. Um `code` que a web
  ainda não conhece mantém o `detail` da API.
- O `web.yml` falha se a Variable `API_BASE_URL` não existir e roda quando
  `packages/api-contracts/typescript/**` muda.
- Estado de servidor (cache, carregamento) e renovação de token ficam para a primeira feature
  que usar a API (Fase 2).

## Alternativas consideradas

- Compilar o código-fonte gerado junto com a web: exigiria afrouxar o `tsconfig` da web inteira.
- Compilar o pacote no CI em vez de versionar `dist/`: menos arquivos no repositório, mas um
  passo a mais no CI e no setup local.

## Consequências

- Mudou o contrato: rodar `generate.sh` e commitar `typescript/` (incluindo `dist/`) junto.
- O `dist/` não deve ser editado; quem o produz é o `generate.sh`.
