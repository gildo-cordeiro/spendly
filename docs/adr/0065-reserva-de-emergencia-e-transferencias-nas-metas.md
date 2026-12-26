# 0065. Reserva de emergência e transferências nas metas

- Status: aceito
- Data: 2026-12-26
- Altera: [0030](0030-metas-financeiras.md) (aportes sem ligação com o saldo)

## Contexto

O Gildo usa a reserva para fechar o mês (em outubro e novembro) e guarda no mês o que sobra. Pediu uma reserva de
emergência no Spendly (issue #377) e que guardar e retirar mexam no saldo sem virar despesa nem receita. O desenho foi
aprovado em 2026-12-26.

## Decisão

- Guardar (aporte) e retirar de **qualquer meta** são transferências. `GET /v1/summaries/{mês}` devolve
  `transfersCents` (guardado menos retirado, por data da movimentação) e o saldo passa a ser receitas menos despesas menos
  transferências; o mesmo vale para a previsão (`forecast.transfersCents`) e para o saldo do histórico. Total de despesas,
  receitas e 50/30/20 não mudam.
- `goal_contributions.amount_cents` passa a ter sinal (negativo é retirada), com `note` opcional (motivo) e
  `affects_balance`. As movimentações anteriores a esta mudança ficam com `affects_balance = false`: só as novas mexem
  no saldo.
- `POST /v1/goals/{id}/withdrawals` retira da meta; não pode passar do guardado (409 `GOAL_INSUFFICIENT_FUNDS`).
- A meta pode ser a **reserva de emergência** (`emergency_reserve`, `reserve_target_months`, padrão 6, editável). Só uma
  ativa por perfil (índice único; 409 `GOAL_RESERVE_EXISTS`, inclusive ao reativar uma arquivada).
- O alvo da reserva é meses vezes a média dos gastos essenciais (grupo Necessidades) dos 3 meses anteriores com gasto,
  calculado na API; sem histórico vale o valor informado (400 `GOAL_TARGET_REQUIRED` se faltar). A resposta traz
  `monthlyEssentialCents` e `coverageMonthsHundredths` (340 é 3,4 meses).
- O MCP ganha `withdraw_from_goal` e os campos da reserva em `create_goal`/`update_goal`.

## Consequências

- Aportes e retiradas deixam de ser só anotações: mudam o saldo exibido no resumo, na previsão e no histórico.
- O alvo da reserva muda conforme os gastos essenciais mudam; o valor guardado não.
- Transferência entre metas ou entre perfis fica de fora (issue #162).
