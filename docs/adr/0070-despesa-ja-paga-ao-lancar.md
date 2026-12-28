# 0070. Despesa lançada já paga

- Status: aceito
- Data: 2026-12-28
- Complementa: [0068](0068-quanto-posso-gastar-ate-o-proximo-salario.md), [0043](0043-importar-despesas-das-notificacoes.md)

## Contexto

Toda despesa criada entrava com as parcelas pendentes, inclusive o Pix importado da notificação do banco, que já saiu
da conta. A pendência ficava no aviso de tarefas e no "a pagar" do Saldo livre até o Gildo marcar o pagamento à mão
(issue #399).

## Decisão

- `ExpenseRequest.paid` (só na criação; ignorado na alteração). Ausente, a API decide: Pix, débito, dinheiro e outros
  entram pagos quando são à vista e não são despesa fixa; crédito, parcelado e fixa ficam pendentes.
- Só as parcelas com vencimento até hoje são marcadas; data futura fica pendente.
- `paid = true` no crédito é `VALIDATION_FAILED`: o crédito é pago pela fatura.
- O instante do pagamento é agora quando o vencimento é hoje e o fim do dia do vencimento quando é anterior. O saldo da
  conta só conta pagamentos depois do ponto de partida (ADR 0068), então lançar um gasto antigo pelo MCP não desconta
  da conta um dinheiro que já tinha saído antes do saldo informado.
- O pago desconta da conta uma vez só (saldo da conta); o pendente sai do "a pagar", sem dupla contagem.
- App e web ganham a linha "Já paguei" no formulário de nova despesa (ligada pela mesma regra, editável). O Pix e o
  débito importados abrem com ela ligada. O MCP aceita `paid`.
- Como o pago passa a ser o normal à vista, a despesa à vista fora do cartão paga pode ter valor, data e forma
  corrigidos (o pagamento é refeito com o mesmo instante) e pode ser excluída. Parcelada e no cartão seguem bloqueadas
  enquanto houver parcela paga (`EXPENSE_HAS_PAID_INSTALLMENTS`).
- Na correção, o pagamento é reavaliado pela mesma regra da criação (à vista, forma que paga na hora e vencimento até
  hoje); data futura ou crédito voltam a pendente. Excluir devolve o valor ao saldo; o rastro da exclusão depende da
  auditoria (#44, adiada).
- O app só envia `paid` quando a pessoa mexe na linha; sem isso vale o padrão da API.
