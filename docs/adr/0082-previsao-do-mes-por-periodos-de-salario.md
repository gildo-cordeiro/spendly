# 0082. Previsão do mês no app: saldo e períodos de salário

- Status: aceito
- Data: 2027-01-02
- Complementa: [0054](0054-previsao-de-saldo-do-fim-do-mes.md)

## Contexto

Na aba Planejamento do app, o cartão "Previsão do mês" listava cada lançamento que ainda vence ("Ainda vence no mês"),
mais de 20 linhas de texto em janeiro. O Gildo não quer essa lista ali (issue #441). Os nomes das compras já aparecem na
Planilha; na Previsão ele precisa saber se sobra dinheiro e quanto ainda sai, e quando.

## Decisão

- `forecast` de `GET /v1/summaries/{mês}` ganha `periods` e `overdueCents` (campos novos; `upcoming` e `dailyTotals` ficam
  para a web).
- `periods` corta o que ainda vence pelo primeiro dia de salário do mês, vindo de `/v1/account/salary-days` (padrão 15 e 30):
  `BEFORE_SALARY` (do dia seguinte a hoje, ou do dia 1, até a véspera), `SALARY_DAY` e `AFTER_SALARY`. Se o salário já
  passou ou é hoje, vira um período só, `REST_OF_MONTH`, até o fim do mês. Período sem lançamento não vem. A soma de cada
  período é feita na API.
- `overdueCents`: parcelas do mês corrente vencidas antes de hoje e não pagas; zero em outros meses. Elas continuam dentro
  de `spentCents`, então o saldo previsto não muda.
- App: o cartão mostra o saldo, receitas, já gasto e uma linha por período, com "Atrasado" em vermelho quando houver e
  "Nada mais vence neste mês ✓" quando não houver nada. Mês já encerrado vira "Fechamento do mês", só com o saldo final.
  "Parcelas a vencer" e "Fixas a vencer" saíram da tela, pois estão dentro dos períodos.
- A web não muda: continua completa, com a lista.

## Consequências

- Mudar os dias de salário muda o corte da previsão.
- O app deixa de mostrar o nome de cada compra que vence; para isso há a Planilha.
