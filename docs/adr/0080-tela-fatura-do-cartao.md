# 0080. Tela Fatura do cartão

- Status: aceito
- Data: 2026-12-30
- Complementa: [0050](0050-fatura-ao-lado-do-cartao.md)

## Contexto

A tela Cartões só mostra a fatura até o próximo vencimento (0050). O Gildo quer ver a fatura de qualquer mês, trocar
entre meses e cartões e conferir todas as compras (issue #427). A Planilha mostra o mês inteiro com todas as formas de
pagamento; a fatura é de um cartão só.

## Decisão

- `GET /v1/cards/{id}/invoices/{month}` devolve a fatura do mês de vencimento (AAAA-MM): `closingDate`, `dueDate`,
  `amountCents`, `status` (`OPEN` antes do fechamento, `CLOSED` depois dele, `PAID` quando todas as parcelas estão pagas)
  e `purchases` (compra, data, parcela que cai na fatura, valor e se está paga), da mais recente para a mais antiga.
  Vale para qualquer mês, inclusive sem compras, e para cartão arquivado; cartão de outro perfil dá 404.
- O fechamento é calculado na API: no mês do vencimento se o dia de vencimento é maior que o de fechamento, senão no
  mês anterior (mesma regra de `InvoiceCalendar`), com o último dia do mês em meses curtos.
- Web e app ganham a tela Fatura: troca de cartão, setas de mês, situação, total, Pagar/Desfazer (os mesmos endpoints
  `pay` e `unpay` por mês, 0049) e a lista completa. Na web a rota é `/cartoes/:cardId/fatura?mes=AAAA-MM`; sem `mes`,
  abre na primeira fatura não paga do cartão.
- A tela Cartões fica enxuta: cada cartão leva à Fatura e mantém a fatura atual com Pagar/Desfazer. Editar e arquivar
  passam para a Fatura (menu ⋮ no app, botões na web); reativar continua em Cartões, nos arquivados.
- Pagar na Fatura ou na Planilha mexe nas mesmas parcelas, então um aparece no outro.

## Consequências

- Os clientes não calculam fechamento, total nem situação; só escolhem o mês a exibir.
- A fatura de um mês sem compras vem vazia e com situação `OPEN` ou `CLOSED`, nunca `PAID`.
