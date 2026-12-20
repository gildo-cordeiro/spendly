# 0030. Metas financeiras com aportes manuais

- Status: aceito
- Data: 2026-12-20

## Contexto

O doc Upgrade pede metas (viagem, reserva, casa própria) com progresso visível, individuais e do casal
(issue #142). O Gildo decidiu que os aportes são registrados à mão: a meta não lê saldo nem despesas.

## Decisão

- Tabelas `goals` (nome, valor em centavos, prazo opcional, arquivamento) e `goal_contributions`
  (valor em centavos, data, quem registrou), com `shared_account_id` opcional em `goals`, como nas demais
  entidades (ADR 0023). Segue o perfil ativo (`profile=PERSONAL|COUPLE`).
- `/v1/goals`: listar (sem arquivadas por padrão), criar, detalhar, alterar, arquivar e reativar;
  `POST /v1/goals/{id}/contributions` e `DELETE .../contributions/{contributionId}`.
- O progresso é calculado na API: `savedCents`, `remainingCents`, `progressBasisPoints` (limitado a 10000)
  e `status` (`IN_PROGRESS`, `ACHIEVED`, `OVERDUE` quando o prazo passou sem atingir).
- Meta arquivada preserva o histórico e não aceita aportes (409 `GOAL_ARCHIVED`). Não há exclusão de meta.
- No casal, os dois veem e aportam; cada aporte guarda quem o registrou.

## Consequências

- Aportes são lançamentos manuais; não há integração com o orçamento nem com o saldo.
- Quem sai da conta compartilhada perde o acesso às metas do casal (como nas despesas); os aportes que registrou permanecem.
- Metas ainda não entram no humor financeiro (ADR 0029).
- Aportes só podem ser removidos, não editados.
