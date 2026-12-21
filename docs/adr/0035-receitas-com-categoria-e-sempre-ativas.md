# 0035. Receitas com categoria e sempre ativas

- Status: aceito
- Data: 2026-12-21
- Substitui em parte: [0018](0018-receitas-por-mes-de-referencia.md) (a preferência `incomeTrackingEnabled`)

## Contexto

Cadastrar receita exigia ligar o "controle de receitas" nas preferências, e a receita não tinha categoria. O Gildo
pediu um botão único para lançar despesa ou receita, com categorias nas duas e sem chave para ligar (issue #182).

## Decisão

- `categories` ganha `kind` (`EXPENSE` ou `INCOME`), definido na criação e imutável. O nome é único por tipo
  entre as categorias ativas do perfil.
- Categorias de receita ficam sempre em `UNCLASSIFIED` e fora do 50/30/20. `budgetGroup` passa a ser obrigatório
  só para despesa.
- `GET /v1/categories` aceita `kind` e devolve `EXPENSE` por padrão, então os clientes atuais seguem iguais.
  Despesas e despesas fixas só aceitam categoria de despesa, e receitas só aceitam categoria de receita.
- Todo perfil recebe Salário, Extra e Rendimento (cadastro, conta compartilhada e a migração V19).
- `incomes.category_id` é opcional. Excluir categoria de receita em uso responde `CATEGORY_IN_USE`.
- Receitas passam a valer sempre: resumo, humor e histórico somam as receitas do mês sem consultar a preferência.
  `incomeTrackingEnabled` foi removida do contrato, da entidade e do banco (migração V21, issue #190).
  `PUT /v1/account/preferences` aceita só `mascot`.

## Consequências

- `incomeCents` do resumo nunca mais vem nulo; o contrato mantém o campo opcional até a limpeza.
- Receita fixa (repetição mensal) vem em outra mudança, espelhando a despesa fixa.
