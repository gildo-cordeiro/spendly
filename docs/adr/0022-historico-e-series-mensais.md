# 0022. Histórico mensal calculado sob demanda, sem snapshots

- Status: Aceita
- Data: 2026-12-20

## Contexto

A web precisa de gráficos mensais, comparação entre meses, receitas x despesas e distribuição por forma de
pagamento (#35), e o histórico financeiro não pode ser reescrito por mudanças de configuração.

## Decisão

- `GET /v1/history/months?from=&to=` devolve um item por mês do intervalo (máximo 24 meses, `INVALID_PERIOD`),
  inclusive meses vazios: despesas (parcelas que vencem no mês), parte paga, receitas, `goalTransfersCents` (guardado nas metas menos
  retirado, positivo quando guardou) e saldo (receitas − despesas − `goalTransfersCents`). Receitas e saldo são
  `null` com o controle de receitas desligado. A web mostra o valor das metas na dica e nos cards do gráfico e
  omite do gráfico os meses vazios do começo do período; a tabela mês a mês mostra todos.
- `GET /v1/history/months/{mês}/distribution` devolve o total por forma de pagamento (as cinco, sempre presentes)
  e por categoria, em pontos-base somando 10000, com o perfil ativo (`profile`).
- Nada é gravado como snapshot: os números saem de despesas, parcelas e receitas, que já têm data própria. O que
  poderia mudar com a configuração fica guardado por mês (renda e percentuais em `monthly_plans`, ADR 0021;
  receitas pelo mês de referência, ADR 0018), então editar um mês não altera os outros.

## Alternativas consideradas

- Tabela de fechamento mensal com valores congelados: duplica dados e exige reprocessar ao corrigir um lançamento.

## Consequências

A consulta lê todas as parcelas do intervalo; com no máximo 24 meses isso é aceitável, e o limite protege o custo.
A classificação 50/30/20 das categorias não guarda histórico: reclassificar uma categoria altera os indicadores
de meses passados (ADR 0021).
