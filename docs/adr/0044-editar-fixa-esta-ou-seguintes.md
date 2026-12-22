# 0044. Editar fixa: só esta ou esta e as seguintes

- Status: aceito
- Data: 2026-12-22
- Complementa: [0034](0034-despesa-fixa-no-formulario.md), [0036](0036-receita-fixa-no-formulario.md), [0038](0038-fixas-geradas-ao-abrir-o-mes.md)

## Contexto

Editar o lançamento de uma despesa ou receita fixa mudava o molde da fixa e, por consequência, só os meses ainda não
abertos. Os meses seguintes já gravados (ADR 0038) ficavam com os valores antigos, e não havia como alterar apenas
o lançamento daquele mês sem mexer na fixa. O Gildo pediu que o app e a web perguntem se a edição vale só para aquela
ocorrência ou para ela e as seguintes.

## Decisão

- `ExpenseRequest` e `IncomeRequest` ganham `recurringScope` (`THIS` ou `THIS_AND_FOLLOWING`), usado só na alteração
  de um lançamento que já é fixa e continua fixa (`recurring` verdadeiro). Ausente equivale a `THIS_AND_FOLLOWING`,
  que mantém o comportamento anterior para clientes antigos.
- `THIS` altera apenas o lançamento editado. O molde não muda, então meses ainda não abertos nascem com os valores
  de antes.
- `THIS_AND_FOLLOWING` altera o lançamento, o molde e os lançamentos dos meses seguintes que já foram gravados. Meses
  anteriores nunca mudam. Despesa seguinte com parcela paga é preservada como está; receita não tem pagamento, então
  todas as seguintes mudam.
- O dia do mês dos seguintes só muda quando a edição trocou o dia da fixa; a regra do dia 31 (último dia do mês)
  continua valendo.
- Desmarcar a fixa segue o ADR 0038 e independe do escopo.
- App e web perguntam antes de salvar, só quando a pessoa edita uma fixa que continua fixa. Cancelar a pergunta volta
  ao formulário sem perder o que foi digitado.

## Consequências

- Nenhuma migração: as ocorrências já têm `recurring_expense_id`/`recurring_income_id`.
- A edição em lote roda na mesma transação da alteração; os lançamentos seguintes são carregados em uma consulta e as
  parcelas únicas são recriadas só quando valor ou data mudam.
- Cartão continua fora da despesa fixa (ADR 0039), então a edição em lote não toca em cartão.
