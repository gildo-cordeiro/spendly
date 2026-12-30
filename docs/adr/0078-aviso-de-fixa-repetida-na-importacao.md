# 0078. Aviso de despesa fixa repetida na importação do banco

- Status: aceito
- Data: 2026-12-30

## Contexto

A cobrança de uma fixa no cartão (ex.: Wellhub) também chega como notificação do banco. Importada, ela criava uma segunda
despesa com nome levemente diferente ("Wellhub CORDEIRO") e as duas apareciam em Tarefas (issue #423).

## Decisão

- Ao carregar os rascunhos de "Para revisar", o app lista as despesas do mês dos rascunhos (±5 dias) e procura uma despesa
  fixa existente com o **mesmo valor da parcela**, **vencimento a até 5 dias da data da compra** e **nome parecido** (um
  nome, sem acento e em minúsculas, contém todas as palavras do outro).
- Achando, o rascunho ganha a etiqueta "Parece a fixa X" e o formulário abre com um aviso mostrando a fixa, com
  "Já é essa, descartar aviso" (descarta o rascunho) e "Lançar mesmo assim" (segue o fluxo normal).
- É só um aviso: nada é bloqueado nem alterado, e o app não calcula valores. Se a consulta falhar, não há aviso.
- Receitas e compras sem fixa parecida não mudam.

## Consequências

- Sem endpoint novo nem mudança de contrato: a comparação usa a listagem de despesas que o app já consome.
- Compras com nome muito diferente da fixa não são detectadas; o caminho é o usuário descartar o rascunho.
