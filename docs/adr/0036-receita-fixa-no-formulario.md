# 0036. Receita fixa marcada no formulário

- Status: aceito
- Data: 2026-12-21

## Contexto

Receitas também se repetem (salário, aluguel recebido). A despesa fixa já funciona pela marca no formulário
([0034](0034-despesa-fixa-no-formulario.md)); a receita deve seguir o mesmo modelo (issue do botão único).

## Decisão

- Tabela própria `recurring_incomes` (molde) e `incomes.recurring_income_id`, espelhando as despesas, sem
  endpoints separados e sem unificar as tabelas agora.
- `recurring` no pedido de receita: `true` cria ou atualiza o molde, `false` encerra a repetição e a receita já
  lançada fica, ausente mantém o estado. A resposta traz `recurring`.
- A API gera o lançamento do mês na primeira consulta (receitas, resumo, histórico e humor), em transação própria
  e com o molde travado; dia 31 vira o último dia do mês e o mês de referência é o do lançamento.
- Excluir o último lançamento de uma fixa encerra o molde. Categoria de receita com molde ativo ou encerrado não
  pode ser excluída (`CATEGORY_IN_USE`).

## Consequências

- Ao consultar um mês futuro (receitas, despesas, resumo, histórico ou humor), a geração vai até esse mês, no máximo 12 meses à frente do atual; sem isso a fixa não apareceria nos meses seguintes (issue #196).
- Alterar a receita fixa vale para os meses seguintes; os já gerados ficam como estão.
- Receitas fixas não entram em previsão de compromissos.
