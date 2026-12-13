# 0006. Usar a NavigationBar do Flutter, sem pacote de rotas, no app mobile

- Status: Aceita
- Data: 2026-12-13

## Contexto

A spec (seção 4) pede uma navegação inferior com três destinos fixos: Tarefas (esquerda),
Resumo (centro, destino inicial) e Planilha mensal (direita), com o mês e o ano sempre
visíveis no canto superior direito. O mês escolhido vale para as três telas. As próximas
telas (formulário de despesa, login, conta compartilhada) abrem por cima dessa estrutura, e o
toque num lembrete abre o formulário de despesa.

## Decisão

- A casca do app (`lib/app/home/HomeShell`) usa `NavigationBar` e `IndexedStack` do Flutter,
  sem pacote de rotas. O `IndexedStack` preserva o estado de cada aba ao trocar.
- Os destinos ficam no enum `HomeDestination`, na ordem da spec; Resumo é o inicial.
- O mês de referência selecionado fica na casca e é passado para as telas. O `MonthPicker`
  fica nas `actions` da `AppBar` no modo compacto ("dez. 2026"; o leitor de tela ouve o nome
  completo), e o título da `AppBar` é o nome curto da aba, para os dois caberem em 360dp. O mês inicial vem de quem cria o app (`main` usa a data do
  aparelho), o que deixa os testes determinísticos.
- Telas abertas por cima (formulário, detalhes) usam o `Navigator` padrão.
- Cada tela fica em `lib/features/<feature>/`; a casca e o design system ficam em `lib/app/`.

## Alternativas consideradas

- `go_router` com `StatefulShellRoute`: traz rotas por URL, deep links e redirecionamento
  por estado, mas é uma dependência e uma configuração a mais para três abas fixas. Volta à
  mesa se o redirecionamento de login ou os deep links ficarem complexos com o `Navigator`.
- `BottomNavigationBar`: componente do Material 2; a `NavigationBar` é a versão Material 3,
  alinhada ao tema do app.

## Consequências

- Nenhuma dependência nova; a navegação é testável com widget tests simples.
- Deep links e redirecionamento por login, se vierem, são feitos à mão sobre o `Navigator`.
  Trocar para um pacote de rotas fica restrito à casca e pede um novo ADR.
- O mês inicial vindo do aparelho serve só para a seleção inicial. Quando a Fase 2 trouxer
  dados, o mês corrente e os limites do `MonthPicker` passam a vir da API.
- Gerência de estado e injeção de dependência continuam em aberto: o mês selecionado é
  estado local da casca até a Fase 2 precisar compartilhá-lo com dados da API.
