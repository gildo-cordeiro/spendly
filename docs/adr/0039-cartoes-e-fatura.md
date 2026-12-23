# 0039. Cartões de crédito e data da fatura

- Status: aceito
- Data: 2026-12-21
- Complementa: [0034](0034-despesa-fixa-no-formulario.md)

## Contexto

A despesa só guardava a forma de pagamento. Quem usa cartão de crédito paga a compra no vencimento da fatura, não na
data da compra, então o mês em que a parcela pesa no bolso dependia de um cadastro que não existia (issue #198).

## Decisão

- Tabela `cards` (V23) por perfil, como as categorias: `user_id` mais `shared_account_id` opcional, nome único entre os
  ativos de cada perfil, arquivar em vez de excluir. Guarda apelido, bandeira, últimos 4 dígitos (nunca o número
  completo), cor, dia de fechamento e dia de vencimento (1 a 31).
- `expenses.card_id` é opcional e só vale com forma de pagamento `CREDIT` (`INVALID_CARD` nos outros casos, para
  cartão inexistente, de outro perfil ou arquivado; manter um cartão arquivado depois é permitido, como nas categorias).
- Com cartão, a 1ª parcela vence no vencimento da fatura em que a compra entra, e as demais nos vencimentos seguintes.
  Sem cartão nada muda: a 1ª vence na data da compra.
- Regra da fatura (`InvoiceCalendar`): compra antes do dia de fechamento entra na fatura que fecha no mês; do dia de
  fechamento em diante, na seguinte. Se o dia de vencimento é maior que o de fechamento, a fatura vence no mês do
  fechamento; senão, no mês seguinte. Dia 31 vira o último dia dos meses mais curtos, sem deslocar as parcelas
  seguintes (cada uma volta ao dia de vencimento do cartão).
- Mudar fechamento ou vencimento do cartão vale só para compras novas ou refeitas; parcelas já geradas mantêm a data
  (histórico preservado). Trocar o cartão da despesa, ou mudar valor, data ou nº de parcelas, refaz as parcelas com as regras atuais do cartão e
  segue a trava de parcela paga. Não há snapshot de fechamento e vencimento por compra.
- Despesa fixa não aceita cartão (`INVALID_CARD`): as ocorrências geradas todo mês não passam pela fatura. Fixa no
  cartão fica para uma evolução, com `card_id` em `recurring_expenses`.
- Premissa de fechamento: a compra feita no próprio dia de fechamento entra na fatura seguinte.

## Consequências

- O resumo, a planilha e o plano já somam pela data da parcela, então passam a refletir a fatura sem outra mudança.
- Limite, valor usado e tela de fatura ficam para depois, se o Gildo pedir.
- Cartão não tem exclusão: só arquivar. Se precisar excluir sem despesas, entra numa evolução.
- A planilha (web e app) filtra por cartão: `GET /v1/expenses` aceita `cardId` ou `withoutCard=true` (juntos, `VALIDATION_FAILED`); o filtro só aparece com forma de pagamento `CREDIT` ou sem forma escolhida.
