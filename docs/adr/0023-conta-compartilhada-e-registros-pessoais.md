# 0023. Conta compartilhada como dona opcional dos registros

- Status: Aceita
- Data: 2026-12-20

## Contexto

Duas pessoas dividem uma conta financeira e mantêm dados pessoais separados (#40). Despesas, categorias, receitas
e orçamento precisam poder ser pessoais ou da conta compartilhada, e uma despesa compartilhada conta uma única vez
no resumo conjunto.

## Decisão (Gildo, 2026-12-20)

- `shared_accounts` guarda a conta; `shared_account_members` guarda os integrantes. Não há papéis: são um casal,
  então os dois integrantes têm as mesmas permissões (Gildo, 2026-12-20). Um índice único em `user_id` limita cada
  usuário a uma conta (`ALREADY_IN_SHARED_ACCOUNT`).
- Perfis (Gildo, 2026-12-20): cada pessoa tem o perfil pessoal e, se estiver numa conta, o perfil do casal. O cliente
  alterna entre eles e tudo o que registra vai para o perfil ativo; por isso o campo `expenses.scope` será
  aposentado na #43.
- Qualquer integrante pode desfazer o vínculo quando quiser (#42). Quem sai perde o acesso ao perfil do casal e
  mantém o pessoal intacto; os registros do casal, inclusive os que a pessoa registrou, ficam com quem permanece,
  que pode convidar outra pessoa. Assim o histórico financeiro é preservado. Os convites pendentes feitos por
  quem sai são cancelados. Se a última pessoa sai, a conta e todos os registros do casal são apagados na mesma
  transação (`DELETE /v1/shared-account/membership`, #42; decisão do Gildo em 2026-12-21, issue #220). Contas já órfãs
  antes dessa mudança não são apagadas automaticamente.
- `categories`, `expenses`, `incomes` e `budgets` ganham `shared_account_id` opcional: nulo é pessoal, preenchido
  é da conta compartilhada. O usuário que registrou continua gravado (`user_id`/`registered_by`), então todo
  registro tem um responsável.
- Unicidade que era por usuário vira parcial: nome ativo de categoria e orçamento por mês valem por usuário
  quando `shared_account_id` é nulo e por conta quando não é, para o pessoal e o compartilhado do mesmo mês
  coexistirem.
- Endpoints: `POST /v1/shared-account` cria a conta e `GET /v1/shared-account` devolve a do usuário logado
  (`NOT_FOUND` sem conta). Convites (#41), permissões (#42), resumo conjunto (#43) e auditoria (#44) vêm depois.
- Perfil ativo (#43): despesas, categorias, resumo mensal e histórico aceitam `profile=PERSONAL|COUPLE` (padrão
  `PERSONAL`). `ProfileResolver` traduz o perfil em `Ownership(userId, sharedAccountId?)`; `COUPLE` sem conta dá
  `FORBIDDEN`. No perfil pessoal só aparece o que a pessoa registrou com `shared_account_id` nulo; no do casal,
  tudo da conta, para os dois integrantes, contado uma única vez. O registro nasce no perfil ativo e a categoria
  precisa ser do mesmo perfil. A migração V13 remove `expenses.scope` e cria as 13 categorias padrão para as
  contas já existentes; a conta nova as recebe ao ser criada. Nenhum endpoint gravava `shared_account_id` antes da
  #43, então as despesas antigas marcadas como `SHARED` permanecem pessoais de quem as registrou: não havia casal
  a que atribuí-las.
- Mudança incompatível: `scope` sai de `Expense`/`ExpenseRequest` e os clientes passam a enviar `profile`; app e web
  deixam de oferecer o filtro Tudo/Pessoais/Compartilhadas até o seletor Pessoal / Casal (#45, #46).
- Receita, orçamento e planejamento 50/30/20 também seguem o perfil (#43): os endpoints `/incomes`, `/budgets` e
  `/plans` aceitam `profile`, cada conta tem um orçamento e um planejamento por mês (V14 acrescenta
  `monthly_plans.shared_account_id` e os índices únicos parciais) e qualquer integrante os altera. A receita do
  resumo e do histórico aparece quando quem consulta ativou o acompanhamento de receitas na sua conta.
- O resumo mensal traz `byRegistrant` (#134): quanto cada pessoa registrou no mês e sua participação em pontos-base,
  calculado na API; cada despesa conta uma vez.

## Alternativas consideradas

- Tabelas separadas para o compartilhado: isolam mais, mas duplicam código e consultas do resumo.
- Só despesas compartilháveis: contraria o critério da #40 e deixaria categorias e orçamento do casal de fora.

## Consequências

Toda consulta passa a decidir entre pessoal e compartilhado pelo `shared_account_id`; as checagens de acesso
ficam na API (#42). Registros existentes continuam pessoais, sem migração de dados.
