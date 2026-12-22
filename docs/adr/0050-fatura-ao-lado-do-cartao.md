# 0050. Fatura em aberto ao lado do cartão

- Status: aceito
- Data: 2026-12-22
- Complementa: [0049](0049-pagar-fatura-do-cartao.md)

## Contexto

Escolher o mês num painel para pagar a fatura ficou estranho (issue #293): o Gildo quer ver a ação já ao lado do
cartão, enquanto a fatura não foi paga.

## Decisão

- `GET /v1/cards/invoices` devolve, para os cartões ativos do perfil, as faturas (`cardId`, `month`, `dueDate`,
  `amountCents`, `paid`). O mês é o do vencimento das parcelas e o valor é a soma delas, calculados na API.
- Entram as faturas com vencimento até o próximo vencimento do cartão (`InvoiceCalendar.nextDueDate`, fuso
  America/Fortaleza) que ainda têm parcela pendente, atrasadas inclusive, e as pagas a partir do mês passado, para
  permitir o desfazer. Parcelas dos meses seguintes não aparecem.
- Web e app mostram, junto do cartão, uma linha por fatura (no app, dentro do bloco do cartão, com fechamento e vencimento em etiquetas e a fatura paga numa linha compacta): em aberto (mês, vencimento, valor e "Pagar", com
  confirmação), atrasada (em vermelho) ou paga ("✓ paga" e "Desfazer"). O ícone de recibo e a escolha de mês saem.
- Os endpoints `pay` e `unpay` por mês (0049) continuam os mesmos.

## Consequências

- Uma fatura marcada como paga por parcelas individuais também aparece como paga; "Desfazer" só volta a pendente o
  que o pagamento da fatura marcou (`paid_with_invoice`), então nesse caso não muda nada.
- Fatura sem compras não aparece.
