# 0066. Rendimento estimado da reserva pelo CDI e ajuste ao saldo real

- Status: aceito
- Data: 2026-12-26
- Complementa: [0065](0065-reserva-de-emergencia-e-transferencias-nas-metas.md)

## Contexto

A caixinha onde o Gildo guarda a reserva rende 100% do CDI, e o rendimento entrava no Spendly só quando ele lançava a
diferença à mão (receita Rendimento mais um Guardar do mesmo valor). Pediu para o Spendly simular o rendimento (issue
#381). O orçamento é zero e a API roda no Cloud Run, com CPU só durante a requisição.

## Decisão

- A taxa diária do CDI vem da série 12 do SGS do Banco Central (`api.bcb.gov.br`, dado aberto, sem chave e sem custo).
  A API consulta só o que falta, no momento em que a reserva é lida, e guarda em `cdi_rates` (V38). Não há tarefa
  diária. Se o Banco Central falhar, a reserva continua funcionando, sem estimativa. O dado atrasa uns dias: depois da
  última taxa publicada vale a última, nos dias úteis.
- A estimativa é calculada só na API (`ReserveYieldCalculator`) e vem em `Goal.yieldEstimate`: rendimento bruto, IOF,
  IR e líquido, desde o último ajuste (ou o primeiro depósito), a `Goal.cdiPercent` do CDI (padrão 100, de 1 a 200).
  Cada depósito rende como um lote; retiradas saem dos lotes mais antigos. O imposto é provisionado como se tudo fosse
  resgatado hoje: IOF regressivo nos 30 primeiros dias e IR de 22,5% (até 180 dias), 20% (até 360), 17,5% (até 720) e
  15% acima, sobre o rendimento.
- A estimativa é só informativa: não entra no guardado, no saldo do mês nem nas receitas.
- **Ajustar ao saldo real** (`POST /v1/goals/{id}/yield-adjustments`, só na reserva) recebe o saldo do banco e lança a
  diferença como movimentação do tipo `YIELD`. Para mais: receita "Rendimento" e o mesmo valor guardado (saldo do mês
  não muda, como já era feito à mão); a receita fica ligada à movimentação e some junto com ela. Para menos: só reduz a
  reserva (`affects_balance = false`), porque o dinheiro nunca passou pelo mês.
- Toda movimentação tem tipo (`DEPOSIT`, `WITHDRAWAL`, `YIELD`). Um depósito pode ser marcado como rendimento (e voltar)
  em `PUT /v1/goals/{id}/contributions/{id}/kind`; só muda a etiqueta e o ponto de partida da estimativa.
- O MCP ganha `adjust_reserve_to_balance` e `set_goal_contribution_kind`, e `update_goal` aceita `cdiPercent`.

## Consequências

- A estimativa difere do banco (teste com o histórico de 2026: cerca de 20% a mais de rendimento), e o ajuste ao saldo
  real corrige a diferença e recomeça a estimativa dali.
- A tabela de IR/IOF vale hoje; se a lei mudar, é uma alteração no calculador.
- A primeira leitura depois de dias sem abrir a reserva espera a resposta do Banco Central (limite de 3 segundos),
  dentro da transação da consulta, sem conexão extra do pool. Se o Banco Central falhar, a reserva abre sem estimativa
  e a próxima tentativa só acontece depois de 10 minutos (6 horas quando dá certo).
- Convenção de dias: cada depósito rende a partir do dia seguinte; um ajuste ao saldo real recomeça a estimativa no dia
  seguinte ao ajuste. A data do ajuste não pode ser futura nem anterior à última movimentação.
- O "rendimento real" mostrado nas telas é uma subtração de exibição (saldo menos o que foi depositado), aprovada no
  desenho; ela não é gravada.
- A receita criada pelo ajuste só pode ser removida junto com a movimentação ligada a ela.
