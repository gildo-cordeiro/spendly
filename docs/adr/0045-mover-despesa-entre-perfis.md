# 0045. Mover despesa entre os perfis Pessoal e Casal

- Status: aceito
- Data: 2026-12-22
- Complementa: [0023](0023-conta-compartilhada-e-registros-pessoais.md), [0026](0026-perfil-ativo-no-app.md), [0039](0039-cartoes-e-fatura.md)

## Contexto

A despesa pertence ao perfil ativo no momento do cadastro (`shared_account_id` nulo ou o da conta). Quem cadastrava no
perfil errado só podia excluir e cadastrar de novo, perdendo a data de registro e o status das parcelas.

Categoria e cartão também pertencem a um perfil, então a despesa movida não pode continuar apontando para os do perfil
antigo.

## Decisão

- `POST /v1/expenses/{id}/move` com `targetProfile` (`PERSONAL` ou `COUPLE`), a partir do perfil ativo da requisição.
  Valor, data, parcelas e status de pagamento ficam como estão.
- Categoria: a de mesmo nome (sem distinguir maiúsculas) no destino; se não existir, a API cria uma igual (nome, cor,
  ícone e grupo 50/30/20). O cliente pode mandar `categoryId` do destino para escolher outra.
- Cartão: o de mesmo nome no destino; sem correspondente, a despesa fica sem cartão e as parcelas passam a vencer na data
  da compra. O cliente pode mandar `cardId` do destino. Como trocar o cartão refaz as parcelas, a API responde
  `EXPENSE_HAS_PAID_INSTALLMENTS` se alguma já estiver paga.
- Despesa do casal só sai por quem a registrou (`FORBIDDEN`), para ninguém levar para o pessoal o que o outro lançou.
  Despesa fixa não se move (`CONFLICT`). Destino igual ao perfil de origem é `BAD_REQUEST`; destino casal sem conta
  compartilhada é `FORBIDDEN`.
- App e web mostram, no formulário da despesa, em qual perfil ela será salva (só para quem tem conta compartilhada) e
  oferecem "Mover para o Casal/Pessoal" na própria despesa, com confirmação que avisa quando o cartão pode se perder.

## Consequências

- `expenses.shared_account_id` deixa de ser imutável (`updatable = true`); só o `move` o altera.
- Mover do casal para o pessoal tira o registro da visão do outro membro, por isso a restrição a quem registrou.
- Sem tela para escolher categoria/cartão do destino: o mapeamento por nome cobre o caso comum e a categoria criada pode
  ser editada depois.
