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
  quem sai são cancelados. Se a última pessoa sai, a conta fica sem integrantes e os registros ficam guardados,
  sem acesso (`DELETE /v1/shared-account/membership`, #42).
- `categories`, `expenses`, `incomes` e `budgets` ganham `shared_account_id` opcional: nulo é pessoal, preenchido
  é da conta compartilhada. O usuário que registrou continua gravado (`user_id`/`registered_by`), então todo
  registro tem um responsável.
- Unicidade que era por usuário vira parcial: nome ativo de categoria e orçamento por mês valem por usuário
  quando `shared_account_id` é nulo e por conta quando não é, para o pessoal e o compartilhado do mesmo mês
  coexistirem.
- Endpoints: `POST /v1/shared-account` cria a conta e `GET /v1/shared-account` devolve a do usuário logado
  (`NOT_FOUND` sem conta). Convites (#41), permissões (#42), resumo conjunto (#43) e auditoria (#44) vêm depois.
- `expenses.scope` (`PERSONAL`/`SHARED`) segue como está até a #43, que o aposenta em favor do perfil ativo.

- Nenhum endpoint grava `shared_account_id` ainda. Quando as issues #42 e #43 passarem a gravá-lo, as consultas
  pessoais existentes ganham o filtro `shared_account_id is null`, para o compartilhado não aparecer nem somar
  duas vezes nos totais pessoais.

## Alternativas consideradas

- Tabelas separadas para o compartilhado: isolam mais, mas duplicam código e consultas do resumo.
- Só despesas compartilháveis: contraria o critério da #40 e deixaria categorias e orçamento do casal de fora.

## Consequências

Toda consulta passa a decidir entre pessoal e compartilhado pelo `shared_account_id`; as checagens de acesso
ficam na API (#42). Registros existentes continuam pessoais, sem migração de dados.
