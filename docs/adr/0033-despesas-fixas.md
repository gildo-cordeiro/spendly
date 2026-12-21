# 0033. Despesas fixas e total comprometido

- Status: substituído em parte pelo [0034](0034-despesa-fixa-no-formulario.md)
- Data: 2026-12-20

## Contexto

O doc "Especificação funcional — Tela Resumo" pede o total das despesas fixas do mês seguinte e o total
comprometido (parcelas mais fixas). A API não tinha despesas recorrentes (issue #166).

## Decisão

- Nova tabela `recurring_expenses` (descrição, valor em centavos, categoria, dia do mês de 1 a 31, ativa), com
  `shared_account_id` opcional e o perfil ativo (`profile=PERSONAL|COUPLE`), como nas demais entidades (ADR 0023).
- `/v1/recurring-expenses`: listar (só ativas por padrão), criar, detalhar, alterar, `deactivate` e `activate`.
  Não há exclusão: desativar preserva o histórico.
- A despesa fixa é um **molde de previsão**: não gera despesas nem parcelas. Por isso não se soma duas vezes com
  uma compra parcelada; cada obrigação é cadastrada como parcelada (despesa) ou como fixa, nunca nas duas.
- Em meses mais curtos o vencimento cai no último dia (dia 31 em fevereiro vira 28 ou 29).
- `GET /v1/summaries/{mês}` ganha `nextMonthRecurring` (total integral das fixas ativas e a lista) e
  `committedCents` = parcelas pendentes do mês seguinte + fixas. É previsão, não saldo.

## Consequências

- A despesa fixa ainda não vira lançamento no mês; pagar ou acompanhar uma fixa fica para quando houver necessidade.
- Alterar o valor de uma fixa vale para todos os meses futuros, sem versionar o histórico de valores.
- O total comprometido não considera fixas pausadas nem receitas.
