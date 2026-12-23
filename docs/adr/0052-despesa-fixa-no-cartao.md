# 0052. Despesa fixa no cartão de crédito

- Status: aceito
- Data: 2026-12-23
- Complementa: [0038](0038-fixas-geradas-ao-abrir-o-mes.md), [0039](0039-cartoes-e-fatura.md), [0044](0044-editar-fixa-esta-ou-seguintes.md)

## Contexto

O ADR 0039 deixou a despesa fixa fora do cartão (`INVALID_CARD`). Assinaturas mensais no cartão (streaming, seguro
do cartão, aplicativos) são fixas por natureza e precisam cair na fatura certa todo mês, sem serem lançadas à mão
(issue #317).

## Decisão

- `recurring_expenses.card_id` (V32, opcional, referência a `cards`) guarda o cartão do molde.
- `cardId` passa a valer junto de `recurring`, sempre com `paymentMethod` CREDIT. As demais regras do cartão
  (do mesmo perfil, não arquivado na criação) continuam.
- Cada ocorrência gerada nasce com o `cardId` do molde, e sua parcela vence na fatura em que a compra entra,
  pela regra do `InvoiceCalendar` (a data da compra é o dia da fixa no mês).
- Alterar com `THIS_AND_FOLLOWING` troca o cartão do molde e refaz as parcelas das ocorrências seguintes sem
  parcela paga. Com `THIS`, só a ocorrência editada muda de cartão.
- Mudar o fechamento ou o vencimento do cartão vale só para as ocorrências geradas depois (ADR 0039).
- Mover a fixa de perfil continua proibido, então o cartão do molde nunca cruza perfis.
- Mobile e web mostram o campo Cartão também com "Despesa fixa" marcada (design aprovado pelo Gildo em 2026-12-23).
- Abrir um mês futuro gera também as ocorrências dos dois meses anteriores a ele (a partir do mês seguinte ao atual),
  porque a compra feita num mês pode vencer até dois meses depois, na fatura do mês aberto. Sem isso, o Resumo de
  fevereiro não mostrava a fixa de 20/01 no cartão que vence em 05/02 enquanto janeiro não fosse aberto. Ajusta a
  regra "sem gerar os meses entre o atual e ele" do ADR 0038 (issue #321).
