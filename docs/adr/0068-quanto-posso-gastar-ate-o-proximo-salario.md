# 0068. Saldo livre até o próximo salário

- Status: aceito
- Data: 2026-12-28
- Complementa: [0054](0054-previsao-de-saldo-do-fim-do-mes.md), [0065](0065-reserva-de-emergencia-e-transferencias-nas-metas.md)

## Contexto

O "saldo do mês" (receitas menos despesas do mês de calendário) não bate com a conta no fim do mês: os salários caem
nos dias 15 e 30 e o dinheiro de um período paga contas que vencem no seguinte (aluguel e Itaú vencem dia 05). O Gildo
pediu um número só, no lugar do saldo do mês, que diga quanto ele pode gastar sem faltar para o que já vence
(issue #391).

## Decisão

- **Saldo livre** = saldo da conta − o que vence e não foi pago até o dia antes do próximo salário que ainda não
  caiu − o que falta guardar no mês pelo plano de poupança. Vem em `MonthlySummary.spendable`, calculado só na API, e
  substitui o saldo do mês na tela (app e web) onde existir. Aparece só no perfil Casal e no mês corrente; no Pessoal e
  nos outros meses as telas seguem como antes. O Pessoal não tem o número por ora.
- **Saldo da conta calculado, não digitado.** O usuário informa o saldo uma única vez, o ponto de partida
  (`PUT /v1/account-balance`, tabela `account_balances`). Daí em diante o saldo é: ponto de partida + receitas
  recebidas depois da data do ponto − parcelas pagas depois do instante do ponto − transferências líquidas para metas
  depois da data do ponto. Receita conta na sua data, nunca antes; pagamento conta quando foi marcado, porque é aí que o
  dinheiro sai. Pagar uma conta tira o mesmo valor do saldo e do que vence, então o número não muda.
- **Salário que cai antes da data lançada.** `incomes.received_on` guarda o dia em que o usuário marcou a receita como
  já recebida (`POST /v1/incomes/{id}/received`, só vale para data futura); passa a contar nesse dia. No ponto de
  partida o usuário diz quais receitas de data futura já estão no saldo. Mudar a data da receita limpa a marca.
- **Dias de salário** são 15 e 30 (último dia do mês em fevereiro), fixos no código. O próximo salário "que ainda não
  caiu" é o primeiro desses dias depois de hoje sem uma receita marcada como recebida naquela data; se o salário de
  30/12 já caiu, o período vai até 14/01. No dia do salário a receita (data de hoje) já conta e o período avança.
- **O que falta guardar** é o plano de poupança do mês de hoje (receitas do mês × % de poupança) menos o que já foi
  guardado no mês (despesas do grupo de poupança mais depósitos líquidos nas metas, sem o rendimento), nunca negativo.
  Mesmo com o período cruzando a virada do mês, vale o mês de hoje; o do mês seguinte entra quando ele começa.
- **Planejamento** passa a contar os depósitos líquidos em metas (sem o rendimento) no uso do grupo de poupança, que
  antes mostrava R$ 0,00 porque só olhava despesas.
- `pendingReceipts` lista receitas com data nos próximos 3 dias ainda não marcadas, para o botão "Já caiu".

## Consequências

- Um lançamento retroativo (pagamento marcado depois do ponto de partida para algo pago antes dele) é descontado de
  novo; o ponto de partida deve ser informado com tudo já em dia. Ação feita no mesmo dia do ponto, depois dele, só é
  vista se for pagamento; receita ou meta do próprio dia ficam no saldo informado.
- Os dias de salário fixos são uma limitação conhecida; se mudarem, vira configuração por conta.
- Não há aviso por push de "o salário caiu?": a confirmação é pelo botão "Já caiu" nos detalhes.

## Atualização: dias de salário configuráveis

Os dias de salário deixam de ser fixos em 15 e 30. Ficam por perfil na tabela `salary_days` (1 a 4 dias, entre 1 e 31) e, sem configuração, valem 15 e 30. A tela de Configurações sugere os dias das receitas fixas da categoria Salário, mas só entra como dia de salário o que a pessoa marcar. Mudar os dias recalcula o número na hora e não mexe em histórico. Também há as ferramentas `get_salary_days` e `set_salary_days` no MCP.
