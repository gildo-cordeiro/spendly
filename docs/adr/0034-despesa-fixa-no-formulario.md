# 0034. Despesa fixa marcada no formulário de despesa

- Status: aceito
- Data: 2026-12-21
- Substitui em parte: [0033](0033-despesas-fixas.md)

## Contexto

Cadastrar a despesa fixa em uma tela própria, só para a previsão do Resumo, obrigava a registrar a mesma conta duas
vezes (o molde e o lançamento do mês). O Gildo pediu marcar "fixa" no próprio formulário de despesa (issue #180).

## Decisão

- `ExpenseRequest.recurring` (opcional) e `Expense.recurring`: a despesa marcada como fixa, só à vista, repete todo mês.
- Ao marcar, a API cria um molde em `recurring_expenses` (agora com forma de pagamento e `last_generated_month`) e liga
  a despesa a ele (`expenses.recurring_expense_id`). A tabela do ADR 0033 é reaproveitada; sem endpoints próprios, os
  `/v1/recurring-expenses` foram removidos.
- A API gera o lançamento de cada mês, pendente, na primeira consulta do mês (despesas, tarefas do dia e resumo, que
  também alimenta histórico, planejamento e humor). A geração roda em transação própria, trava o molde e avança
  `last_generated_month`, então não duplica e não recria um mês cujo lançamento foi excluído. Meses sem consulta são
  gerados juntos na consulta seguinte.
- Editar uma despesa fixa atualiza o molde para os meses seguintes; desmarcar encerra o molde e solta os lançamentos
  já gerados; excluir um lançamento exclui só aquele mês, e excluir o último encerra o molde.
- Fixa com parcelas é rejeitada (`INVALID_INSTALLMENTS`). Vencimento em mês curto cai no último dia.
- A previsão do Resumo (`nextMonthRecurring`, `committedCents`) continua saindo dos moldes ativos.

## Consequências

- As fixas já cadastradas pela tela antiga viram moldes que passam a gerar lançamentos a partir do mês seguinte à migração.
- Ao consultar um mês futuro (receitas, despesas, resumo, histórico ou humor), a geração vai até esse mês, no máximo 12 meses à frente do atual; sem isso a fixa não apareceria nos meses seguintes (issue #196).
- Uma fixa registrada com data passada gera os meses até o atual de uma vez.
- Mudar o valor vale daqui para a frente; os lançamentos já gerados não mudam.
