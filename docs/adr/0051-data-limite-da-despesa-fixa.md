# 0051. Data limite da despesa fixa

- Status: aceito
- Data: 2026-12-23
- Complementa: [0034](0034-despesa-fixa-no-formulario.md), [0038](0038-fixas-geradas-ao-abrir-o-mes.md), [0044](0044-editar-fixa-esta-ou-seguintes.md)

## Contexto

Uma despesa fixa repetia para sempre até ser desmarcada. Contas com prazo (curso, financiamento sem parcelas no
cartão) obrigavam a lembrar de encerrar a fixa no mês certo. O Gildo pediu uma data limite opcional (issue #311).

## Decisão

- `recurring_expenses.end_month` e `recurring_incomes.end_month` (V31, opcionais) guarda o mês da última cobrança, sempre como o dia 1 do mês.
  A granularidade é mensal porque a fixa vence num dia fixo do mês.
- `ExpenseRequest.recurringUntil` (`AAAA-MM`) e `Expense.recurringUntil`, só com `recurring` verdadeiro. Ausente
  significa sem fim. Mês anterior ao da data da despesa é rejeitado (`VALIDATION_FAILED`).
- A geração (catch-up e mês aberto adiante) e a previsão do Resumo ignoram a fixa nos meses depois do limite.
- Alterar com `THIS_AND_FOLLOWING` troca o limite do molde (ausente remove o limite) e apaga as ocorrências já
  gravadas depois do novo limite que não têm parcela paga. Com `THIS`, o limite não muda.
- O servidor MCP mantém o limite atual quando `update_expense` não informa `recurringUntil`.

## Consequências

- Nada é gravado adiante: o limite só impede a geração, ao contrário de repetir a fixa em vários meses de uma vez.
- Ampliar o limite depois que o mês já passou não recria meses já "puláveis" no passado; vale daí em diante.
- Receita fixa ganhou o mesmo campo (`recurring_incomes.end_month`, `IncomeRequest.recurringUntil`), com as mesmas regras.
