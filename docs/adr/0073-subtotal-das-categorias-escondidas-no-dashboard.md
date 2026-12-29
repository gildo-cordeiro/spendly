# 0073. Subtotal das categorias escondidas no dashboard da web

- Status: aceito
- Data: 2026-12-29
- Complementa: [0072](0072-total-dos-itens-filtrados-e-selecionados-na-planilha.md)

## Contexto

O cartão "Despesas por categoria" do dashboard mostra as 6 maiores categorias e uma linha "Ver mais N categorias"
(issue #409). O Gildo aprovou o desenho com o total das categorias escondidas nessa linha, para que nada fique de fora
mesmo com a lista recolhida.

## Decisão

- A linha "Ver mais" mostra o valor e a participação das categorias escondidas. A web só soma, em centavos inteiros e
  em pontos-base, os valores que `/v1/summaries` já devolveu para essas categorias, sem regra de negócio.
- Segue a exceção pontual do ADR 0072 à regra de que a web não calcula totais. Como a API distribui os pontos-base
  somando 10000, a soma das escondidas fecha com a das categorias exibidas.

## Consequências

- Cálculos de negócio (50/30/20, saldos, parcelas) seguem só na API.
- Se o subtotal passar a depender de regra (por exemplo, agrupar em "Outras"), ele deve vir da API.
