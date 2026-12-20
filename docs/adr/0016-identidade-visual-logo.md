# 0016. Identidade visual: logo e ícone do app

- Status: substituído pelo [ADR 0027](0027-identidade-visual-2.md)
- Data: 2026-12-20

## Contexto

O app usava o ícone padrão do Flutter e a web, o favicon padrão do Vite. O Gildo escolheu,
entre quatro propostas, o "S duplo" com hastes de cifrão: dois arcos (lilás em cima,
branco embaixo) formam um S, com duas hastes curtas no topo e embaixo.

## Decisão

- Um só desenho, em um tile azul `#5275D8` de cantos arredondados (raio 116 em 512).
- Mobile: ícone legado em PNG e ícone adaptativo (fundo `ic_launcher_background`, primeiro plano
  com o desenho na zona segura). Na tela de login o logo é desenhado com `CustomPainter`
  (`SpendlyLogo`), usando os tokens da paleta, o que cobre o modo escuro sem nova dependência.
- Web: `favicon.svg` com hex fixos (arquivo estático não lê tokens) e o componente `BrandIcon`
  com as classes de token (`primary`, `accent`, `primary-foreground`).
- O nome "Spendly" continua em texto (Inter na web).

## Consequências

- Mudar a marca exige atualizar o favicon, os PNGs do launcher e os dois componentes.
- Sem dependência nova (orçamento zero).
