# 0063. Parcelas por mês: visão unificada e por cartão

- Status: aceito
- Data: 2026-12-25
- Complementa: [0062](0062-parcelas-por-mes.md)

## Contexto

A primeira tela de parcelas por mês (ADR 0062) deixou o Gildo confuso: muita informação empilhada e nenhuma forma de ver
o total unificado e o de cada cartão. O desenho foi refeito (issue #364) e aprovado em 2026-12-25.

## Decisão

- **API:** `GET /v1/installments/schedule` passa a devolver `cards` (cartões das compras do período, por nome),
  `cardId` (nulo sem cartão) em cada parcela e em cada compra, e em cada mês `endingCount` e `byCard` (`cardId`,
  `totalCents`, `pendingCents`, `endingCents`, `endingCount`; `cardId` nulo agrupa as compras sem cartão). Sem migração.
- Os clientes só filtram e exibem: totais por cartão e a contagem de compras que acabam vêm da API (regra 3).
- **Telas (app e web):** seletor no topo com "Todos" e um item por cartão (mais "Sem cartão" quando existir), cada um
  com o total do mês escolhido. Uma resposta principal por tela: o total do mês, com o aviso de quantas compras acabam e
  quanto o mês seguinte passa a somar, o gráfico por mês do cartão escolhido e **uma** lista com as parcelas do mês.
- **App:** tocar numa compra abre uma folha com andamento, parcela do mês, quanto falta pagar e a última parcela; a lista
  e o gráfico continuam visíveis atrás. A lista de todas as compras e a seção "Acabam/Continuam" saíram.
- **Web:** gráfico em largura total e, abaixo, a tabela das parcelas do mês (compra, cartão, parcela, valor, falta pagar
  e quando acaba), com a opção "Só as que acabam".

## Consequências

- O contrato cresce de forma compatível (campos novos); clientes antigos ignoram o que não conhecem.
- Compras antigas sem cartão (PIX, débito) aparecem na aba "Sem cartão". `cards` inclui cartões arquivados que ainda têm compras no período.
- `cards`, `byCard` e `endingCount` são obrigatórios na resposta; app, web e MCP foram atualizados no mesmo PR.
