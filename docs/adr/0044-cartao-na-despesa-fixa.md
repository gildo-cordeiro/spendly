# 0044. Cartão na despesa fixa

- Status: aceito
- Data: 2026-12-22
- Complementa: [0039](0039-cartoes-e-fatura.md), [0038](0038-fixas-geradas-ao-abrir-o-mes.md)

## Contexto

O ADR 0039 recusava `cardId` em despesa fixa. Quem paga assinaturas no cartão não conseguia marcar o cartão e o campo
sumia no formulário quando "Despesa fixa" estava ligada. O Gildo pediu o cartão sempre disponível no crédito.

## Decisão

- `recurring_expenses.card_id` (V25), opcional, copiado do lançamento que virou fixa e atualizado quando ele muda.
- Cada ocorrência gerada leva o cartão e calcula o vencimento da parcela pela fatura (`InstallmentPlan.forPurchase`),
  com a data da ocorrência como data da compra.
- `INVALID_CARD` continua valendo só para forma de pagamento diferente de crédito, cartão inexistente, de outro perfil
  ou arquivado (manter um cartão arquivado depois continua permitido). Ocorrências geradas depois do arquivamento
  mantêm o cartão, para o histórico não mudar.

## Consequências

- Mudar fechamento ou vencimento do cartão vale para as ocorrências ainda não geradas, como em compras novas.
- Fixas já existentes ficam sem cartão (`card_id` nulo) até o usuário editá-las.
