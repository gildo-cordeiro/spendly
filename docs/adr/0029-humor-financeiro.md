# 0029. Humor financeiro calculado na API

- Status: aceito
- Data: 2026-12-20

## Contexto

Os mascotes da identidade 2.0 mostram o humor financeiro (muito feliz, tranquilo, preocupado,
tristinho). Pela regra do projeto, a conta fica só na API; app e web exibem (issue #137). O doc
pede critérios transparentes, que não dependam só do saldo nem oscilem por pequenas variações.

## Decisão

- `GET /v1/mood?month=YYYY-MM&profile=PERSONAL|COUPLE` devolve `mood`, a `message` no tom do perfil,
  a lista `reasons` (código e texto, sempre ao menos um) e os limites usados em `criteria`.
- Só entram dados do perfil pedido: o humor pessoal ignora os registros do casal e o do casal
  ignora os pessoais. O humor de um usuário nunca muda pela situação do parceiro.
- Sinais, todos sobre o mês pedido (parcelas que vencem nele): orçamento do mês, grupos do plano
  50/30/20 e receitas do mês (só com o controle de receitas ligado). Cada um vira "perto do limite"
  a partir de 80% e "ultrapassado" acima de 100%.
- Regra: qualquer sinal ultrapassado dá `SAD`; senão qualquer sinal perto do limite dá `WORRIED`;
  senão `VERY_HAPPY` quando todos os sinais estão em até 50%; senão `CALM`. Sem nenhum sinal
  (sem orçamento, plano ou receitas) o humor é `CALM` com o motivo `NO_DATA`.
- Os limites (80% e 50%), os mesmos para os três sinais, são configuráveis (`spendly.mood.near-limit-basis-points` e
  `healthy-basis-points`) e aparecem na resposta.
- O humor é por mês, calculado sob demanda, sem snapshots: não há oscilação diária além da que os
  próprios gastos causam.

## Consequências

- No perfil Casal, o controle de receitas segue a preferência de quem consulta (como no resumo e no
  histórico): dois parceiros com a preferência diferente podem ver humores diferentes.
- Despesas sem classificação 50/30/20 não entram no humor; só os três grupos do plano.
- Sem orçamento nem plano do casal, o humor do casal fica `CALM`.

- Metas (#142) e parcelas vencidas ainda não entram. Parcelas vencidas ficaram de fora porque
  despesas já feitas nascem sem pagamento marcado e acenderiam o alerta para todos; fica para
  quando houver uma regra de "compromisso pendente".
- O humor depende do usuário ter orçamento, plano ou receitas; sem eles, é sempre `CALM`.
