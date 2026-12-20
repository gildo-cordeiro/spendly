# 0032. Compromissos do próximo mês no resumo mensal

- Status: aceito
- Data: 2026-12-20

## Contexto

O doc "Especificação funcional — Tela Resumo" pede um card com o que já está comprometido no mês seguinte
ao mês selecionado, com detalhe por compra parcelada (issue #164).

## Decisão

- `GET /v1/summaries/{YYYY-MM}` ganha `nextMonthInstallments`: `totalCents` e `purchases`.
- O mês seguinte é sempre o do resumo mais um, não o da data atual.
- Entram só parcelas **pendentes** com vencimento no mês seguinte, de compras com mais de uma parcela. Parcela paga
  antecipadamente não conta, e compra à vista não é "parcelada".
- Cada compra traz o valor da parcela do mês, `nextNumber`, `paidCount`, `installmentCount` e `remainingCount`
  (parcelas que restam depois da do mês). O progresso é `paidCount / installmentCount`, nunca percentual do valor.
- As compras vêm em ordem de vencimento e depois de descrição. `remainingCount` é posicional (`installmentCount - nextNumber`)
  e não desconta parcelas pagas fora de ordem.
- Respeita o perfil (`PERSONAL`/`COUPLE`) como o resto do resumo.
- `upcomingInstallments` continua como estava (até 10 pendentes depois do mês).

## Consequências

- Despesas fixas e o total comprometido virão com as recorrentes (#166).
- Os clientes só exibem; nenhum cálculo no app ou na web.
