# 0049. Pagar a fatura do cartão de uma vez

- Status: aceito
- Data: 2026-12-22
- Complementa: [0039](0039-cartoes-e-fatura.md)

## Contexto

As parcelas de compra no cartão já vencem no vencimento da fatura (`InvoiceCalendar`), mas só dava para marcar
parcela por parcela como paga. Quem paga a fatura quer informar isso uma vez só (issue #277).

## Decisão

- `POST /v1/cards/{id}/invoices/{month}/pay` marca como pagas todas as parcelas das despesas do cartão que vencem no
  mês `AAAA-MM`; `.../unpay` volta todas para pendente. A fatura é identificada pelo mês de vencimento, sem tabela
  nova: ela continua sendo só a soma das parcelas do cartão no mês.
- Parcelas que já estavam pagas ficam como estão. `expense_installments.paid_with_invoice` (V29) marca as que o
  pagamento da fatura mudou de pendente para paga; o `unpay` da fatura volta a pendente só essas, sem desfazer um
  pagamento individual feito antes. Desfazer o pagamento de uma parcela individual limpa a marca.
- Fatura sem compras responde 200 com `installmentCount` 0. Cartão que não é do perfil ativo responde 404.
- A resposta é `CardInvoice` (`cardId`, `month`, `installmentCount` com as parcelas que mudaram de situação).
- App e web oferecem "Pagar fatura" em cada cartão ativo, perguntando o mês de vencimento, e "Desfazer" para a
  fatura inteira. Parcelas pagas antes do pagamento da fatura (marca ausente) não são desfeitas.

## Consequências

- Não há "status da fatura": se uma compra nova cair numa fatura já paga, essa parcela nasce pendente.
- Depois de pagar, a parcela paga bloqueia mudar valor, data ou nº de parcelas da compra (regra já existente).
