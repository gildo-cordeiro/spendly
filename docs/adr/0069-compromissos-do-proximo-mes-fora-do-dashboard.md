# 0069. Compromissos do próximo mês fora do dashboard da web

- Status: aceito
- Data: 2026-12-28
- Complementa: [0032](0032-compromissos-do-proximo-mes.md), [0064](0064-graficos-do-dashboard-com-recharts.md)

## Contexto

O dashboard da web mostrava os compromissos do próximo mês (parcelas e despesas fixas) e as próximas parcelas junto
com os números do mês selecionado, o que confundia com o mês atual. O Gildo pediu telas limpas, mas com a web completa
(issue #402). O desenho foi aprovado em 2026-12-28.

## Decisão

- **Dashboard (web):** só o mês selecionado. Saem "Compromissos do próximo mês" e "Próximas parcelas".
- **Página Compromissos (antes Parcelas, mesma rota `/parcelas`):** no topo, os cards Parcelas e Despesas fixas do mês
  seguinte ao mês de referência, com o total comprometido, vindos de `nextMonthInstallments`, `nextMonthRecurring` e
  `committedCents` do resumo. Abaixo, "Parcelas por mês" como já era.
- **Sem mudança de API ou de contrato.** O app mobile fica como está: o Resumo dele segue a especificação funcional,
  que inclui os compromissos do próximo mês.

## Consequências

- Nenhuma informação some: as parcelas de cada mês seguem em Compromissos e as fixas do próximo mês também na Planilha.
- O item do menu muda de "Parcelas" para "Compromissos"; o endereço `/parcelas` continua valendo.
