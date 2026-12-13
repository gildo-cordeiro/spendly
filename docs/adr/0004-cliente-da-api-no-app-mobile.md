# 0004. Usar o cliente Dart gerado (dart-dio + built_value) no app mobile

- Status: Aceita
- Data: 2026-12-13

## Contexto

O app precisa falar com a API sem modelos JSON escritos à mão (regra "contrato primeiro") e com
um tratamento único de erros no formato definido no [ADR 0003](0003-convencoes-do-contrato-da-api.md).
Gerência de estado e injeção de dependência ainda não foram escolhidas.

## Decisão

- O cliente é gerado pelo OpenAPI Generator com `dart-dio` e serialização `built_value`, em
  `packages/api-contracts/dart`. O `generate.sh` também roda o `build_runner`; os `.g.dart`
  são versionados, para o app compilar sem passo extra no CI. A versão do gerador fica fixada
  em `openapitools.json`.
- O app depende do pacote por caminho (`path: ../../packages/api-contracts/dart`). O
  `mobile.yml` roda também quando `packages/api-contracts/**` muda.
- `lib/core/api/ApiClient` é o único ponto de acesso: monta o `Dio` com a URL de
  `--dart-define=API_BASE_URL` (padrão `http://10.0.2.2:8080`, a API local vista do emulador)
  e timeouts, e converte qualquer erro em `ApiFailure`: `NetworkFailure`, `UnauthorizedFailure`,
  `ForbiddenFailure`, `ValidationFailure` (erros por campo), `RequestFailure` (com o `code`) e
  `ServerFailure`. Um `code` que o app ainda não conhece não quebra a leitura do erro.
- O build do APK no CI usa a Variable `API_BASE_URL`, obrigatória: o job falha sem ela.
- Como o `ApiClient` chega às telas (injeção, estado) fica para a primeira feature que usar a API.

## Alternativas consideradas

- `dart` (cliente baseado em `http`, sem geração de código): menos dependências, mas sem
  interceptors para a renovação de token que vem na Fase 2.
- `dart-dio` com `json_serializable`: classes mais simples, mas o suporte do gerador a enums e
  campos nulos é menos maduro que o do `built_value`.
- Gerar os `.g.dart` no CI em vez de versionar: deixa o repositório menor, mas o app deixa de
  compilar direto do checkout e o CI fica mais lento.

## Consequências

- Mudou o contrato: rodar `generate.sh` e commitar `dart/` junto (o CI do app roda nessas mudanças).
- Os modelos gerados são imutáveis com builders (`built_value`), um pouco mais verbosos de usar.
