# 0062. Parcelas por mês

- Status: aceito
- Data: 2026-12-25
- Complementa: [0032](0032-compromissos-do-proximo-mes.md); desenho das telas refeito no [0063](0063-parcelas-por-mes-por-cartao.md)

## Contexto

O Resumo só enxerga o mês seguinte (ADR 0032) e as 10 próximas parcelas. Para saber quanto vence em cada mês e quando cada
compra parcelada acaba, era preciso somar a mão. A issue #357 pede essa visão no app e na web. O Gildo aprovou o desenho
em 2026-12-25.

## Decisão

- **Endpoint de leitura** `GET /v1/installments/schedule?from=AAAA-MM&months=N`, no perfil ativo. `from` padrão é o mês
  atual (fuso fixo, ADR 0003); `months` vai de 1 a 60 (`INVALID_SCHEDULE_MONTHS` fora do intervalo) e, ausente, estende até o mês da última parcela,
  limitado a 60 meses a partir do inicial. Sem migração.
- **Quem entra:** compras com mais de uma parcela e ao menos uma parcela pendente a partir do mês inicial, ou com parcela
  vencendo no próprio mês inicial (mesmo paga, para o total do mês não encolher ao pagar). Compras quitadas antes do mês
  inicial ficam de fora. Parcelas pendentes anteriores ao mês inicial não entram em nenhum número.
- **Meses:** um item por mês do período, inclusive os vazios, com `totalCents`, `pendingCents`, `endingCents` (soma das
  últimas parcelas do mês, ou seja, o que deixa de vencer no seguinte) e as parcelas do mês. A última parcela é a de
  número igual a `installmentCount`.
- **Compras:** próxima parcela pendente, parcelas pagas (contando as anteriores à primeira lançada), quanto falta pagar
  e o vencimento da última, da que acaba antes para a que acaba depois. A lista não depende de `months`.
- Os clientes só exibem: totais, alívio e saldo restante vêm da API (regra 3 do projeto).
- **App:** `InstallmentSchedulePage`, aberta pela folha da conta (junto de Cartões); o Resumo não muda. Período em 6
  meses, 12 meses ou tudo; a barra escolhida mostra as parcelas do mês, separando as que acabam das que continuam.
- **Web:** página `/parcelas` no menu, com os mesmos dados e uma tabela ordenável de todas as compras.
- **MCP:** ferramenta `get_installment_schedule`, somente leitura, com os mesmos parâmetros.

## Consequências

- O alívio de um mês para o seguinte é `endingCents` do mês; novas compras lançadas depois não entram na previsão.
- Parcelas de despesas fixas (1 parcela) não aparecem, pois não são compras parceladas.
