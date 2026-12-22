# 0038. Fixas geradas ao abrir o mês

- Status: aceito
- Data: 2026-12-21
- Complementa: [0034](0034-despesa-fixa-no-formulario.md), [0036](0036-receita-fixa-no-formulario.md)

## Contexto

A geração das fixas só ia até o mês atual, então uma receita ou despesa fixa não aparecia ao abrir um mês futuro
(issue #196). Repetir a fixa em vários meses de uma vez e impor um limite foi descartado pelo Gildo.

## Decisão

- Abrir qualquer mês (receitas, despesas, resumo, histórico, humor) gera a ocorrência daquele mês para cada fixa
  ativa, sem gerar os meses entre o atual e ele. Meses que ninguém abre não gravam nada.
- `recurring_occurrences` (V22) marca cada mês gerado por fixa. A marca impede recriar uma ocorrência excluída e evita
  duplicar quando o mês futuro vira o mês atual e a geração em lote o alcança.
- Encerrar a fixa vale daí para a frente: as ocorrências já gravadas depois do mês atual (e do mês do lançamento
  desmarcado) são apagadas, desde que sem parcela paga; as demais viram lançamentos comuns e nada novo é gerado.
- `recurring_occurrences` convive com `last_generated_month`: o marcador cobre os meses abertos adiante, e a data
  cobre tudo até o mês atual. A marcação é atômica (`insert ... on conflict do nothing`), sem depender de lock.
- Os controllers chamam `FixedGeneration.ensureGenerated` antes de qualquer serviço de leitura. A geração roda em
  transação própria e não pode ficar dentro de uma `@Transactional(readOnly = true)`, que seguraria uma segunda
  conexão do pool por requisição (issue #209).
- Reabrir um mês futuro já gerado não faz nada: a checagem procura fixa ativa sem linha em `recurring_occurrences`
  para o mês (`existsMissingOccurrence`), em vez de olhar só `last_generated_month` (issue #210).
- Só há um teto de sanidade de 120 meses à frente, para uma consulta com mês absurdo não gravar lançamentos.

## Consequências

- A ocorrência é gravada na primeira abertura do mês, então pagar, editar ou excluir usam os fluxos de sempre; não há
  lançamento "virtual" sem id.
- Alterar a fixa vale para os meses ainda não abertos; ocorrências já gravadas mantêm seus valores, a menos que a
  edição peça "esta e as seguintes" ([0044](0044-editar-fixa-esta-ou-seguintes.md)).
- Uma projeção sem gravar nada (calculada em cada leitura) exigiria somar fixas projetadas em todos os agregados
  (resumo, plano, histórico, humor) e um id para a ocorrência; fica como evolução possível.
