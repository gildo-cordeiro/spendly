# 0021. Planejamento 50/30/20 guardado por mês

- Status: substituída em parte pela [0040](0040-orcamento-unificado-ao-50-30-20.md)
- Data: 2026-12-20

## Contexto

O método 50/30/20 (#34) compara a renda do mês com o gasto de cada grupo de categorias. Os percentuais podem ser
personalizados, e meses passados não podem mudar quando o usuário altera a configuração atual (#35).

## Decisão

- Cada mês tem o próprio planejamento (`monthly_plans`): renda em centavos e percentuais em pontos-base de
  necessidades, desejos e poupança, somando 10000. Sem percentuais no `PUT /v1/plans/{mês}`, vale 50/30/20.
  `repeat-previous` copia o planejamento mais recente de um mês anterior; mudar um mês não altera os outros.
- A renda é informada pelo usuário, sem depender do controle de receitas (ADR 0018).
- Por grupo, a API devolve valor planejado, usado, restante, percentual usado e situação: `ON_TRACK` até 80% do
  planejado, `NEAR_LIMIT` de 80% a 100% e `EXCEEDED` acima. O resto da divisão em centavos fica nas necessidades,
  para os três grupos somarem a renda.
- O usado vem do resumo mensal (só parcelas que vencem no mês, pessoais e compartilhadas) e usa a classificação
  atual das categorias, então reclassificar uma categoria muda os indicadores. Gasto em categorias sem
  classificação aparece à parte (`unclassifiedCents`).

## Alternativas consideradas

- Uma configuração única do usuário: alterar a renda reescreveria os meses passados.
- Usar a soma das receitas como renda: obriga o controle de receitas, que é opcional.

## Consequências

Cada mês novo precisa de planejamento ou de repetir o anterior. Limites de 80% e 100% estão fixos no código; se
virarem configuráveis, será outra decisão. A classificação de categorias não guarda histórico: reclassificar
também muda meses passados.
