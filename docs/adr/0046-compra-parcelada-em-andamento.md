# 0046. Compra parcelada em andamento e valor da parcela ou do total

- Status: aceito
- Data: 2026-12-22
- Complementa: [0039](0039-cartoes-e-fatura.md)

## Contexto

Quem começa a usar o app no meio de uma compra parcelada já pagou parte das parcelas e costuma saber o valor da
parcela, não o total da compra (issue #245). O cadastro só aceitava compras que começam na parcela 1 e o valor era
sempre o total.

## Decisão

- `expenses.first_installment_number` (V25, padrão 1, entre 1 e `installment_count`) guarda a parcela em que a compra
  entrou. `ExpenseRequest.firstInstallmentNumber` é opcional; maior que `installmentCount` responde
  `INVALID_INSTALLMENTS`.
- Só as parcelas da atual em diante são lançadas, com a numeração original (4/6, 5/6, 6/6). As anteriores não viram
  registro, então não pesam em nenhum mês e não entram nos totais.
- Nesse caso a `date` é a da parcela atual (vencimento sem cartão; data da compra para a fatura com cartão), e as
  seguintes vencem nos meses seguintes. O resto da divisão em centavos fica na parcela 1, que fica de fora.
- `ExpenseRequest.amountType` (`TOTAL`, padrão, ou `INSTALLMENT`) diz o que `amountCents` representa. Com
  `INSTALLMENT` a API guarda o total como parcela × `installmentCount` e as parcelas saem todas iguais; o cálculo fica
  na API, e `Expense.amountCents` segue sendo sempre o total da compra.
- No resumo, `paidCount` de compra em andamento soma as parcelas anteriores à primeira lançada.
- Mudar `firstInstallmentNumber` refaz as parcelas, com a mesma trava de parcela paga.
- App e web só perguntam "o valor informado é" e "parcela atual" quando há mais de uma parcela.

## Consequências

- Ao editar, o formulário mostra o total (é o que a API devolve); o tipo volta a `TOTAL`.
- Em compra em andamento a soma das parcelas lançadas fica abaixo de `amountCents` (as anteriores e o resto de
  centavos ficam de fora); `amountCents` segue sendo o total da compra inteira, não a soma de `installments`.
- Não há como lançar depois as parcelas anteriores: o histórico delas fica fora do app por escolha.
