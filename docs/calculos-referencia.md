# Casos de referência dos cálculos

Os cálculos financeiros ficam na API (regra 3 do `CLAUDE.md`). Este documento descreve o conjunto de casos que
protege essas contas contra regressões (issue #49). Os dados são fictícios.

## Onde estão

- Fixtures: `apps/api/src/test/resources/reference/*.csv`, uma linha por caso, com o resultado esperado.
- Testes: `apps/api/src/test/kotlin/app/spendly/api/reference/ReferenceCasesTest.kt` (um teste parametrizado por CSV) e
  `NoFloatingPointMoneyTest.kt` (varredura do código).
- Os testes de integração por feature (`ExpenseTest`, `PlanningTest`, `SpendableTest` e outros) seguem cobrindo o fluxo
  HTTP; os casos daqui exercitam as funções de cálculo diretamente, com mais combinações de centavos e calendário.

## Como os resultados esperados foram obtidos

Nenhum valor esperado foi copiado da saída do código. Cada coluna de resultado foi calculada à parte, com divisão
inteira e o módulo `calendar` do Python, seguindo a regra escrita aqui:

| Arquivo | Regra de referência |
|---|---|
| `installments.csv` | Parcela = total ÷ n (divisão inteira); o resto de centavos vai para a 1ª. Vencimento = 1º vencimento + k meses, no último dia do mês quando o dia não existe, sem acumular erro de um mês curto para o seguinte. Com dia de vencimento fixo, cada parcela usa esse dia (ou o último do mês). |
| `invoices.csv` | A fatura fecha no dia de fechamento (ou no último dia de um mês curto). Compra antes desse dia entra na fatura do mês; compra no dia ou depois entra na seguinte. A fatura vence no primeiro dia de vencimento posterior ao fechamento. |
| `plans.csv` | Desejos = ⌊renda × pb ÷ 10.000⌋; Poupança idem; Necessidades = renda − desejos − poupança, então a soma é sempre a renda. |
| `shares.csv` | Maior resto (Hamilton): piso de cada fatia em pontos-base, e os pontos que faltam para 10.000 vão para os maiores restos; empate fica com o item que aparece primeiro. |
| `paydays.csv` | Próximo salário = menor dia de pagamento estritamente depois da data, no mês corrente ou no seguinte, com dia 29 a 31 ajustado ao fim de mês curto. |
| `reserve-yield.csv` | Depósito único de R$ 10.000,00, CDI diário de 0,05%, 100% do CDI. Bruto = P × (1,0005^(dias − 1) − 1). IOF regressivo (96% no 1º dia até 0% no 30º) sobre o bruto; IR sobre o restante: 22,5% até 180 dias, 20% até 360, 17,5% até 720, 15% depois. Tolerância de 1 centavo por arredondamento. |

## Dinheiro nunca em ponto flutuante

`NoFloatingPointMoneyTest` falha se encontrar `Double`/`Float` no código da API, colunas `double precision`, `real`,
`float`, `numeric` ou `decimal` nas migrações (a única exceção é a taxa diária do CDI, `daily_rate`, que é taxa e não
dinheiro) ou número fracionário no contrato OpenAPI.

## Como acrescentar um caso

Acrescente uma linha ao CSV com o resultado calculado à mão ou em planilha (nunca rodando o código para ver o que sai).
Se o caso mostrar um resultado diferente do código, o código está errado ou a regra aqui precisa ser discutida:
abra uma issue com um exemplo em reais do que aparece e do que deveria aparecer.
