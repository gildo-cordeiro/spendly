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

## Metas no humor (#160)

- Só valem para o mês corrente (as metas descrevem o agora; um mês passado não muda por causa delas) e
  só as metas do perfil pedido, ativas, com prazo e ainda não alcançadas. Meta sem prazo, arquivada ou
  alcançada não pesa.
- Meta com prazo vencido e não alcançada é "comprometida": `GOAL_OVERDUE`, humor `SAD`.
- Meta no prazo mas com progresso abaixo do ritmo linear (tempo decorrido desde a criação até o
  prazo) menos a tolerância é `GOAL_BEHIND_SCHEDULE`, humor `WORRIED`. A tolerância (padrão 20%) é
  configurável (`spendly.mood.goal-tolerance-basis-points`) e aparece em `criteria`.
- Meta em dia conta como sinal saudável (0% usado), então ter só metas em dia dá `VERY_HAPPY`.
- A saída de `GOAL_OVERDUE` é alcançar, arquivar ou ajustar o prazo da meta; não há janela de esquecimento.
- Meta em dia é sinal suficiente para `VERY_HAPPY` mesmo sem orçamento, plano ou receitas (o doc lista
  "metas em dia" como condição de muito feliz). Sem metas elegíveis e sem os outros sinais, segue `CALM`.
- Cada código aparece uma vez em `reasons`, com o menor progresso entre as metas afetadas.

## Consequências

- No perfil Casal, o controle de receitas segue a preferência de quem consulta (como no resumo e no
  histórico): dois parceiros com a preferência diferente podem ver humores diferentes.
- Despesas sem classificação 50/30/20 não entram no humor; só os três grupos do plano.
- Sem orçamento nem plano do casal, o humor do casal fica `CALM`.

- Parcelas vencidas ainda não entram. Ficaram de fora porque despesas já feitas nascem sem
  pagamento marcado e acenderiam o alerta para todos; fica para quando houver uma regra de
  "compromisso pendente".
- O humor depende do usuário ter orçamento, plano, receitas ou metas com prazo; sem eles, é sempre `CALM`.
