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
sai idêntico. Dependências entre features seguem de `service` para `service`/`domain`, nunca de
`domain` para `web`.

## Alternativas consideradas

- Pastas por camada no topo (`controller/`, `service/`...): espalha uma mesma feature por vários
  lugares e cada feature nova mexe em todos.
- Manter plano: o problema só cresce.

## Consequências

Fica fácil achar e revisar o que pertence a uma feature, e cada pasta é pequena. Em contrapartida,
classes `internal` ou de visibilidade de pacote que atravessam camadas precisam ser públicas ou
`internal` do módulo. Arquivo novo deve entrar na camada certa, seguindo este padrão.
