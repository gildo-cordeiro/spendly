# 0054. Previsão de saldo do fim do mês

- Status: aceito
- Data: 2026-12-24
- Complementa: [0018](0018-receitas-por-mes-de-referencia.md), [0033](0033-despesas-fixas.md)

## Contexto

O resumo mensal mostra o saldo do mês (receitas menos todas as parcelas do mês), mas não diz quanto já saiu e quanto
ainda vai sair até o último dia. O Gildo aprovou o desenho em 2026-12-24: app na aba Planejamento (o Resumo fica só
com os componentes do doc) e web com a visão completa.

## Decisão

- `GET /v1/summaries/{mês}` ganha `forecast`, calculado só na API: receitas do mês, `spentCents` (parcelas pagas ou
  vencidas até hoje; uma parcela atrasada e não paga conta como gasto), `upcomingInstallmentsCents` e `upcomingFixedCents` (parcelas pendentes que ainda vencem no
  mês, separando as de despesa fixa), `balanceCents` e a lista `upcoming` em ordem de data.
- "Hoje" usa o fuso do produto (`UserTimeZone`, America/Fortaleza, ADR 0003). Mês passado não tem nada a vencer; mês futuro tem tudo a vencer.
- Conta só o que já está lançado: compras novas ainda vão reduzir o saldo. Não projeta média de gastos.
- Sem migração: tudo sai das parcelas e receitas existentes. As fixas do mês já viram parcelas pela geração do
  ADR 0038.
