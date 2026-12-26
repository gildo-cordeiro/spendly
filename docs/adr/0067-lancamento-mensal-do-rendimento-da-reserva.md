# 0067. Lançamento mensal automático do rendimento da reserva

- Status: aceito
- Data: 2026-12-26
- Complementa: [0066](0066-rendimento-estimado-da-reserva-pelo-cdi.md)

## Contexto

A estimativa do ADR 0066 só mostra uma prévia entre dois ajustes ao saldo real, e o trabalho de lançar o rendimento
continuava manual (issue #385). O Gildo pediu que o Spendly lance o rendimento sozinho todo mês, avise quem usa a
reserva e deixe conferir e corrigir o valor. A API roda no Cloud Run com CPU só durante a requisição, então não há
tarefa agendada dentro dela, e o orçamento é zero.

## Decisão

- Um workflow do GitHub Actions (`reserve-yield.yml`, gratuito) chama `POST /internal/jobs/reserve-yield` todo dia de 3
  a 10, às 09:30 em Fortaleza. O endpoint não usa segredo cadastrado: exige o token OIDC que o próprio GitHub Actions
  emite (`permissions: id-token: write`), e a API confere a assinatura com as chaves públicas do GitHub, o emissor, a
  audiência `spendly-api-jobs`, o repositório e o workflow `reserve-yield.yml` na `main`. Um token de outro
  repositório, de outra branch ou de outro workflow é recusado. Não entra no contrato OpenAPI.
- Para cada reserva ativa, o job lança o rendimento líquido estimado do mês anterior, datado do último dia do mês, como
  Rendimento (receita Rendimento mais depósito do mesmo valor, como no ajuste manual), sem mudar a sobra do mês. A
  estimativa recomeça no dia seguinte, como em qualquer ajuste.
- O CDI do Banco Central sai com uns dois dias de atraso. O job só lança quando as taxas cobrem o fim do mês (até 4 dias
  antes, por causa de fim de semana e feriado); senão espera, e o dia seguinte tenta de novo.
- Não duplica: índice único parcial por (meta, data) nas movimentações automáticas, mais a checagem antes de lançar, e a
  meta é bloqueada para escrita durante o lançamento. Também não lança se já houver ajuste ao saldo real depois do fim
  do mês, para não contar o rendimento duas vezes.
- A movimentação ganha a marca `automatic`, que as telas mostram como "Automático" com o botão "Conferir com o banco",
  que abre o ajuste ao saldo real já existente (para mais ou para menos, sempre neutro no mês).
- O lançamento automático não gera o aviso "registrou uma receita" do casal. Em vez disso, o Spendly manda uma
  notificação (FCM) com o valor para os dois do Casal, ou para o dono da reserva pessoal. Cada pessoa liga ou desliga
  em Avisos (`reserveYield`, padrão ligado) e o aviso respeita "mostrar o valor".

## Consequências

- A movimentação automática não pode ser removida (409): apagá-la faria o job lançar de novo no dia seguinte. A correção
  é sempre o ajuste ao saldo real.
- Se alguma reserva falhar, o endpoint responde 500 e o workflow fica vermelho (o GitHub avisa por e-mail); como o job é
  idempotente, o dia seguinte repete só o que faltou.
- O lançamento lê o CDI (e, se faltar, consulta o Banco Central, com limite de 3 segundos) dentro da transação da
  reserva, uma reserva por vez; é o mesmo compromisso do ADR 0066.

- Se o agendamento falhar nos 8 dias, o mês não é lançado; o job pode ser chamado de novo à mão com `?month=AAAA-MM`.
- O valor lançado é uma estimativa; a correção é pelo ajuste ao saldo real, que cria uma segunda movimentação em vez de
  editar a automática.
- A API precisa alcançar `token.actions.githubusercontent.com` para ler as chaves públicas (já tem saída para a internet).
