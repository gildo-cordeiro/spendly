# 0072. Total dos itens filtrados e selecionados na planilha da web

- Status: aceito
- Data: 2026-12-29
- Complementa: [0070](0070-despesa-ja-paga-ao-lancar.md)

## Contexto

O Gildo quer ver, na planilha da web, o valor total dos itens filtrados e, quando marca itens, o total dos selecionados
(issue #407). A busca por texto e o filtro de status rodam no cliente, então a API não tem como devolver esses totais.

## Decisão

- A tabela ganha linhas de rodapé (`footerRows`): "Total dos selecionados" (só com itens marcados, destacada) e "Total
  dos filtrados" (ou "Total" sem filtro), nas colunas Valor total e Valor do mês.
- É uma exceção pontual à regra de que a web não calcula totais: o cliente só soma, em centavos inteiros, os valores que a API
  já devolveu para as linhas exibidas, sem regra de negócio. Os totais do mês continuam vindo de `/v1/summaries`.
- A soma cobre todas as páginas do filtro. "Valor total" de uma despesa parcelada é o valor da compra inteira; o total do
  mês está na coluna Valor do mês.

## Consequências

- Cálculos de negócio (50/30/20, saldos, parcelas) seguem só na API; o padrão não vale para eles.
