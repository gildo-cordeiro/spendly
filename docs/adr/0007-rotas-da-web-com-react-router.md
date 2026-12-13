# 0007. Usar o React Router no modo data na web

- Status: Aceita
- Data: 2026-12-13

## Contexto

A web tem seis telas (Dashboard, Planilha, Categorias, Planejamento, Conta compartilhada e
Configurações) num layout com menu lateral e seletor de mês. O endereço precisa identificar a
tela e o mês, para recarregar a página ou compartilhar o link sem perder o contexto. O
Cloudflare Pages já devolve o `index.html` para qualquer caminho (`public/_redirects`).

## Decisão

- Rotas com `react-router` (v8) no modo data: `createBrowserRouter` em `src/main.tsx` e a
  árvore em `src/app/routes.tsx`, com `AppLayout` como rota pai e as telas como filhas. Rotas
  desconhecidas caem numa página "Página não encontrada" dentro do layout.
- Caminhos em pt-BR: `/`, `/planilha`, `/categorias`, `/planejamento`,
  `/conta-compartilhada` e `/configuracoes`. Os itens do menu ficam em `src/app/navigation.ts`.
- O mês de referência fica na query `?mes=YYYY-MM` (`useReferenceMonth`), mantido pelos links
  do menu. Sem `mes` ou com valor inválido, vale o mês atual no fuso `America/Fortaleza`. É
  uma exceção provisória à regra de que o mês vem da API: serve só para a seleção inicial, e
  na Fase 2 o mês inicial passa a vir da API (por exemplo, num loader da rota pai).
- Abaixo de 900px o menu vira gaveta, aberta por um botão com `aria-expanded`, fechada ao
  navegar, pelo fundo escurecido ou com Esc. Com a gaveta aberta, o foco vai para o primeiro link
  e o resto da página fica `inert`.
- A rota pai tem um `errorElement` em pt-BR, no lugar da tela padrão do React Router.

## Alternativas consideradas

- TanStack Router: tipagem de rotas e search params mais forte, mas mais configuração e
  geração de código para seis telas.
- Roteamento próprio com `history`: sem dependência, mas teria que reimplementar links ativos,
  rotas aninhadas e testes com memória.
- Mês em estado global em vez da URL: perderia o mês ao recarregar ou compartilhar o link.

## Consequências

- Telas novas entram como filhas do layout em `routes.tsx` e, se forem do menu, em
  `navigation.ts`.
- Os loaders e actions do modo data ficam disponíveis para quando as telas buscarem dados da
  API (Fase 2), sem trocar a forma de declarar rotas.
- Testes de navegação usam `createMemoryRouter` com a mesma árvore de `routes`.
