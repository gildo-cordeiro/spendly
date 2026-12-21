# 0040. Orçamento unificado ao 50/30/20, com a renda vinda das receitas

- Status: aceito
- Data: 2026-12-21
- Substitui em parte: [0020](0020-orcamento-mensal.md), [0021](0021-planejamento-50-30-20-por-mes.md)

## Contexto

O Planejamento tinha dois cartões que respondiam quase à mesma pergunta: "Orçamento do mês" (um teto único de
gasto) e "Renda e método 50/30/20" (limite por grupo). Os dois não se falavam e a renda do 50/30/20 precisava ser
digitada, mesmo com as receitas do mês já cadastradas (ADR 0035 tornou as receitas sempre ativas). O Gildo pediu um
cartão só.

## Decisão

- O orçamento mensal sai: a tabela `budgets` é removida (V24), assim como `/v1/budgets`, `NO_PREVIOUS_BUDGET`
  e os códigos de humor `BUDGET_NEAR_LIMIT`/`BUDGET_EXCEEDED`.
- A renda do 50/30/20 é a soma das receitas do mês no perfil (a mesma do resumo). `monthly_plans.income_cents`
  é removida (V24) e `PlanRequest` passa a ter só os três percentuais.
- `monthly_plans` guarda só os percentuais por mês. Mês sem registro usa 50/30/20, então `GET /v1/plans/{mês}`
  nunca responde `NOT_FOUND`; com renda zero os valores planejados são zero e nenhum grupo fica `EXCEEDED`.
  `DELETE` desfaz percentuais personalizados do mês (responde `NOT_FOUND` se não havia registro); os clientes
  restauram o padrão enviando um `PUT` sem percentuais.
- O teto de gastos é necessidades + desejos planejados, e a API o devolve em `MonthlyPlan.spendingCeilingCents` (clientes não calculam). `MonthlySummary.budget` (`BudgetStatus`) continua no
  contrato, agora calculado assim: o gasto contra o teto é o do mês fora da poupança (inclui categorias sem
  classificação) e o campo é nulo quando o mês não tem receitas.
- O humor deixa de ter o sinal de orçamento: os grupos do plano e as receitas do mês já cobrem o mesmo risco. Os
  grupos só entram quando o mês tem receitas.

## Alternativas consideradas

- Manter o teto digitado como opção: preserva a liberdade de fixar um teto diferente, mas mantém a duplicidade que
  confundia o uso.
- Guardar um teto próprio dentro do planejamento: mais um número para manter em sincronia com os percentuais.

## Consequências

Quem tinha orçamento perde o valor digitado e passa a ver o teto derivado do 50/30/20. Meses passados mantêm seus
percentuais; a renda de cada mês vem das receitas daquele mês, então editar o mês atual não reescreve os outros.
Mudança incompatível no contrato: clientes antigos que chamam `/v1/budgets` ou enviam `incomeCents` no plano falham.
