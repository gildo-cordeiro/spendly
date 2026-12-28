# 0064. Gráficos do dashboard com Recharts

- Status: aceito
- Data: 2026-12-26
- Substitui em parte: [0013](0013-estilo-da-web-com-tailwind-e-shadcn.md) (gráficos só em CSS e SVG)

## Contexto

O Gildo não gostou do gráfico de receitas e despesas do dashboard da web (sem eixo, sem fluidez, duas séries em lilases
parecidos) nem do espaço vazio ao lado das próximas parcelas. O desenho foi aprovado em 2026-12-26 (issue #375) e ele
escolheu o Recharts.

## Decisão

- `MonthlyBarsChart` (Recharts, MIT, gratuito) desenha barras com volume, eixo em R$, grade, balão com despesas, receitas
  e saldo, e a linha de saldo sobre as barras. Despesas usam `--destructive` e receitas `--success`; o lilás fica para o
  saldo e os destaques. A animação respeita `prefers-reduced-motion`.
- A rosca de categorias continua em SVG próprio: fatias com folga, centro com total ou com a fatia ativa e destaque
  ligado à lista de categorias.
- O card de próximas parcelas ocupa a altura da coluna e ganhou o total e o link "Ver todas" para `/parcelas`. O card saiu do dashboard no ADR [0069](0069-compromissos-do-proximo-mes-fora-do-dashboard.md).
- `TrendLine` saiu: o saldo agora é uma linha no mesmo gráfico.

## Consequências

- O carregamento da web cresce cerca de 90 KB (Recharts).
- Os valores continuam vindo da API; o gráfico só exibe (regra 3).
