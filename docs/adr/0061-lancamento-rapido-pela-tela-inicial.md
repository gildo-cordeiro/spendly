# 0061. Lançamento rápido pela tela inicial do celular

- Status: aceito
- Data: 2026-12-25
- Complementa: [0024](0024-lembretes-locais-no-app.md), [0060](0060-trava-do-app-por-biometria-ou-pin.md)

## Contexto

Para lançar uma despesa ou receita era preciso abrir o app, passar pelo Resumo e tocar no "+". A issue #343 pede um
caminho direto a partir da tela inicial do celular. O Gildo aprovou o desenho em 2026-12-25.

## Decisão

- **Widget "Lançamento rápido"** (`QuickEntryWidget`, Android) com dois botões, "+ Despesa" e "+ Receita". Não mostra
  valores nem saldo, então não expõe dado financeiro na tela inicial e convive com a trava do app.
- **Atalhos ao segurar o ícone** ("Nova despesa" e "Nova receita"), estáticos em `res/xml/shortcuts.xml`.
- Widget e atalhos abrem a `MainActivity` com a ação `app.spendly.action.NEW_EXPENSE` ou `NEW_INCOME`. A activity guarda o
  pedido e o Flutter o lê pelo canal `app.spendly/quick_entry` (`consume`); com o app já aberto, `onNewIntent` avisa
  por `opened`. O pedido é lido uma vez e esvaziado.
- No Flutter, o `SpendlyApp` abre `ExpenseFormPage` ou `IncomeFormPage` assim que há sessão, no perfil ativo, como já
  faz o toque no lembrete. Sem sessão, o pedido espera o login. Qualquer tela aberta é fechada antes.
- Sem dependência nova e sem mudança na API.

## Consequências

- Com a trava ligada (ADR 0060), o formulário abre por baixo da tela de trava e só aparece depois do desbloqueio.
- Só Android; iOS e web não têm equivalente.
