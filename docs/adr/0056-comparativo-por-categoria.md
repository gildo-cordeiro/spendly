# 0056. Comparativo de gastos por categoria com o mês anterior

- Status: aceito
- Data: 2026-12-25
- Complementa: [0055](0055-limite-mensal-por-categoria.md)

## Contexto

O Spendly mostra o gasto por categoria de um mês, mas não responde "o Mercado subiu quanto desde novembro?". A issue #338
pede o comparativo mês a mês por categoria, na web e no app. O Gildo aprovou o desenho em 2026-12-25.

## Decisão

- **Cálculo na API** (regra 3): `GET /v1/categories/comparison?month=` devolve, por categoria com gasto em qualquer um dos
  dois meses, `totalCents`, `previousTotalCents`, `differenceCents`, `changeBasisPoints` e `trend`
  (`UP`, `DOWN`, `SAME`, `NEW`, `NONE`), além dos totais do mês e as maiores alta e queda. Os clientes só exibem.
- **Mesma base do resto do gasto:** soma das parcelas que vencem em cada mês, no perfil ativo (Pessoal ou Casal).
- **Variação em pontos-base**, arredondada para o mais próximo (700 = 7%). Sem gasto no mês anterior não existe percentual:
  `changeBasisPoints` fica ausente e a categoria é `NEW`; sem gasto no mês, é `NONE`.
- **Ordem:** pela maior diferença absoluta em reais, depois pelo nome. Destaques (`biggestIncrease`, `biggestDecrease`)
  só consideram categorias que já tinham gasto no mês anterior, para o percentual existir.
- Categorias sem gasto nos dois meses ficam fora da lista.
- **Só o mês anterior.** Média de vários meses ou outro mês-base ficam para depois.
- **Onde aparece:** card "Comparativo por categoria" no Dashboard da web; no app, na tela Categorias (o Resumo do app
  segue só com os componentes do doc da especificação).

## Consequências

Sem tabela nova nem migração: o endpoint lê as mesmas parcelas do gasto por categoria.
