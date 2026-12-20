# 0019. Organizar os pacotes da API por feature e, dentro dela, por camada

- Status: Aceita
- Data: 2026-12-20

## Contexto

Cada feature de `apps/api` era uma pasta plana. `auth` chegou a 25 arquivos misturando
controllers, serviços, entidades, repositórios, DTOs e eventos, e `expense` a 10. As Fases 3 e 4
trazem orçamento, metas, conta compartilhada e auditoria, então a tendência é piorar.

## Decisão

Manter um pacote por feature (`auth`, `category`, `expense`, `income`, `summary`, `user`) e
dividir cada um em subpacotes por camada, criando só os que a feature precisa:

- `web`: controllers, DTOs de request/response e validações de entrada.
- `service`: casos de uso e transações.
- `domain`: entidades, enums e regras do domínio.
- `repository`: interfaces do Spring Data.
- Extras quando fizer sentido: `auth.token` (emissão e propriedades de tokens) e `auth.event`
  (eventos e listeners de e-mail).

`config`, `error` e `email` continuam planos (poucos arquivos, sem camadas). Testes ficam no
pacote raiz da feature. O pacote base `app.spendly.api` e as rotas não mudam; o contrato OpenAPI
sai idêntico. A regra geral é `web` → `service` → `domain`/`repository`; hoje há duas exceções
pequenas (`ExpenseInstallment` usa `PlannedInstallment` de `service`, e `AuthenticationService`
usa `fitsBcrypt` de `web`) que podem ser movidas quando alguém mexer ali.

## Alternativas consideradas

- Pastas por camada no topo (`controller/`, `service/`...): espalha uma mesma feature por vários
  lugares e cada feature nova mexe em todos.
- Manter plano: o problema só cresce.

## Consequências

Fica fácil achar e revisar o que pertence a uma feature, e cada pasta é pequena. Em contrapartida,
classes `private` ao arquivo que passem a ser usadas por outra camada precisam ganhar `internal`
ou ficar públicas. Arquivo novo deve entrar na camada certa, seguindo este padrão.
