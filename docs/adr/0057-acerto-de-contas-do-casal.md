# 0057. Acerto de contas do casal

- Status: aceito
- Data: 2026-12-25
- Complementa: [0023](0023-conta-compartilhada-e-registros-pessoais.md)

## Contexto

No perfil Casal só se sabia quem **registrou** a despesa, que nem sempre é quem **pagou**. O Resumo mostra a
participação de cada um no que foi registrado, mas não responde "quem deve quanto a quem". O Gildo aprovou o desenho
(web e app) em 2026-12-25 na issue #347.

## Decisão

- **Quem pagou** (V36, `expenses.paid_by`): obrigatório no banco, preenchido com `registered_by` nas despesas
  existentes e nas novas sem pagador informado. `paidBy` é opcional em `ExpenseRequest`; só vale no perfil Casal e
  precisa ser um dos dois integrantes (`INVALID_PAYER`). Na alteração, ausente mantém o atual. Mover a despesa de
  perfil devolve o pagador ao próprio registrante. A despesa fixa guarda o pagador (`recurring_expenses.paid_by`) e as ocorrências geradas o repetem; fixas antigas, sem pagador, usam quem registrou.
- **Cálculo na API** (`GET /v1/shared-account/settlement?month=`): soma as parcelas do casal que vencem no mês (como o
  Resumo) por pagador, divide o total pela regra em vigor e desconta os acertos já registrados para o mês. Saldo
  positivo é a receber, negativo é a pagar. O resto da divisão em centavos fica com o segundo integrante. Aportes de
  meta não entram, pois não são despesas.
- **Regra de divisão** (`settlement_rules`): `EQUAL` (50/50, padrão sem regra gravada), `INCOME` (proporcional à renda
  do mês: receitas do casal por quem registrou, pontos-base pelo maior resto; sem renda, cai em 50/50) e `CUSTOM`
  (um integrante com 1 a 9999 pontos-base e o outro com o resto). Cada regra tem um mês de início; o mês consultado usa
  a mais recente com início até ele. Meses anteriores à mudança mantêm a regra que tinham. Gravar uma regra num mês
  passado recalcula aquele mês.
- **Ligar e desligar** (`settlement_settings.enabled`, padrão ligado): desligado, a API devolve o acerto vazio e as
  telas escondem o recurso. Nada é apagado e, ao religar, tudo volta.
- **Acertos** (`settlement_payments`): "quem entregou", valor, mês que quita, data e observação opcional. O
  recebedor é o outro integrante. O acerto abate o saldo do mês que quita, e qualquer um dos dois pode registrar ou
  remover. A lista mostra todos os meses.
- **Quem sai da conta:** com menos de dois integrantes o acerto vem sem saldo. As tabelas caem junto com a conta
  (`on delete cascade`).
- **Fora do escopo:** prévia do novo saldo antes de gravar uma regra num mês passado (as telas só avisam) e avisos por
  FCM do acerto. Remover um acerto apaga o registro (a auditoria #44 está adiada).

## Consequências

- `ExpenseResponse` ganha `paidBy`; clientes gerados precisam ser regenerados.
- A regra financeira fica só na API, como manda o CLAUDE.md; web e app só exibem.
- Orçamento zero preservado: nenhum serviço novo.

## Conector MCP e menu da web

- `create_expense`, `create_expenses` e `update_expense` aceitam `paidBy`, e `list_couple_members` devolve os ids das duas pessoas, para faturas lançadas pela IA saírem com o pagador certo. Documentado em [docs/mcp.md](../mcp.md).
- Com o acerto desligado, o item "Acerto de contas" some do menu da web. Para ligar de novo há o card "Acerto de contas" em Conta compartilhada.
