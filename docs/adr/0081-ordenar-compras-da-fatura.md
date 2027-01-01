# 0081. Ordenar as compras da Fatura

- Status: aceito
- Data: 2027-01-01
- Complementa: [0080](0080-tela-fatura-do-cartao.md)

## Contexto

Na Fatura (0080) as compras vinham pela data da compra. O Gildo quer ordenar a lista e que ela abra pela data de
lançamento, o dia em que a compra foi registrada no Spendly (issue #435).

## Decisão

- Cada compra de `GET /v1/cards/{id}/invoices/{month}` ganha `registeredAt` (momento do lançamento). A ordem padrão da API
  passa a ser lançamento, mais recente primeiro, desempatada por data da compra, descrição, parcela e id.
- App e web só reordenam a exibição: lançamento (padrão), data da compra, maior valor, menor valor e nome. A ordem da API
  desempata os demais critérios. No app, um botão ao lado de "Compras" abre a escolha; na web, os títulos das colunas
  ordenam. A ordem escolhida não é guardada: a tela sempre abre por lançamento.
- Cada compra mostra "Lançada dd/MM · compra dd/MM" no app; a web ganha as colunas "Lançada em" e "Data da compra".

## Consequências

- Fixas e compras lançadas em lote antes das demais descem na lista; quem quiser a ordem da compra escolhe "Data da compra".
- Nenhum total nem regra financeira muda.
