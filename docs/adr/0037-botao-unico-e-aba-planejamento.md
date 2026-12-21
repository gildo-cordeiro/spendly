# 0037. Botão único de lançamento e aba Planejamento

- Status: aceito
- Data: 2026-12-21

## Contexto

O app tinha um botão "Nova despesa" em cada aba e o cadastro de receita ficava escondido no Planejamento, atrás de
uma chave de controle de receitas. O Gildo pediu um botão só, com despesa e receita categorizadas e fixas, e todo o
planejamento numa aba própria.

## Decisão

- `AddEntryButton` ("+") substitui os botões de Tarefas, Resumo e Planilha. Ao tocar, abre as opções Despesa e
  Receita com animação (sem animação quando o sistema pede para reduzir movimento).
- `IncomeFormPage`: descrição, valor, categoria de receita (lista sem o agrupamento 50/30/20), data e a marca
  "Receita fixa" (ADR 0036). Editar uma receita abre o mesmo formulário.
- O Planejamento vira a 4ª aba da navegação inferior (`PlanningPage(embedded: true)`) e recarrega quando outra tela
  grava algo. Os atalhos "Planejar o mês" do Resumo continuam abrindo a tela cheia.
- A chave "Controlar receitas" sai do app; `incomeTrackingEnabled` deixa de ser lida e escrita (ADR 0035).

## Consequências

- A tela Categorias lista as categorias de receita numa seção "Receitas". O formulário de nova categoria pergunta o
  tipo (despesa ou receita) e, para receita, esconde o grupo 50/30/20. O tipo não muda depois de criada, e categoria
  de receita em uso só pode ser arquivada (não há "mover receitas").
- As listas rolam com folga embaixo para o botão "+" não cobrir o último item (inclusive no Planejamento).
- Na web, a página Categorias ganha o cartão "Receitas"; o formulário pergunta o tipo ao criar (receita não tem grupo 50/30/20) e categoria de receita em uso só pode ser arquivada. O conteúdo ganha folga embaixo para o botão "+" não cobrir o fim das páginas.
- Na web, o mesmo botão "+" fica fixo no layout e abre o formulário de despesa ou de receita numa janela; ao salvar, a página atual é recarregada. O Planejamento já era uma página própria na navegação e perde só a chave de controle de receitas.
