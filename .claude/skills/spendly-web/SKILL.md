---
name: spendly-web
description: Implementa e mantém a aplicação web do Spendly em apps/web (React, TypeScript, Vite, Cloudflare Pages). Use para dashboard, planilha financeira de despesas, gráficos, formulários, categorias, orçamento 50/30/20, conta compartilhada, integração com a API, tokens de design e o deploy da web.
---

# Spendly — Aplicação web (apps/web)

Leia o `CLAUDE.md` da raiz antes de começar: ele prevalece sobre esta skill. Produto e decisões
em `docs/architecture.md`; comandos em `docs/development.md`; deploy em `docs/deploy.md`.

## Antes de escrever código

1. Feature nova só com o ok explícito do Gildo. Proponha um plano curto e espere.
2. Orçamento zero: nenhum serviço ou dependência paga.
3. Biblioteca nova de estado, rotas, gráficos ou componentes: proponha com o motivo; a escolha
   vira ADR em `docs/adr/` no mesmo PR.

## Stack e convenções

- React + TypeScript `strict` + Vite. Lint com oxlint, testes com Vitest.
- Sem `any`, sem `as` desnecessário, sem `@ts-ignore`. Hooks com dependências corretas, sem
  efeito para estado derivado.
- Estilo com Tailwind CSS v4. `src/components/ui` tem só os componentes oficiais do shadcn/ui,
  instalados com `npx shadcn@latest add <componente>` (não edite à mão; `components.json` guarda a
  configuração, `cn` vem de `src/lib/utils.ts`, ADR 0078). Os componentes do Spendly
  (`Button`, `Select`, `DetailsModal`...) ficam em `src/components/app` e compõem os oficiais.
  Ícones `lucide-react`. Sem CSS Modules.
- Cores só pelos tokens de `src/index.css` em classes (`bg-primary`, `text-muted-foreground`,
  `bg-secondary`...); nada de hex solto fora desse arquivo. Cor nova vira token antes.
- Textos visíveis em pt-BR. Código e identificadores em inglês.
- Visual moderno e calmo: fundo `background` com brilho suave, cartões `card` com
  `shadow-card`, ação principal `primary`, lilás (`secondary`/`accent`) para ênfase e seleção.
  Transições curtas; `prefers-reduced-motion` já é respeitado globalmente.
- **Tudo que se adiciona ou edita abre em modal** (decisão do Gildo, 2026-12-22): nova/editar
  meta, aporte, categoria, cartão, despesa, receita, convite do casal e o botão "+". Use
  `DetailsModal` (`src/components/app`), o mesmo do "ver detalhes" do dashboard: título e
  subtítulo no cabeçalho, formulário no corpo e, no fim do `<form>`, a linha de ações com a
  classe `form-actions` (rodapé fixo com Cancelar e Salvar). `wide` para formulários longos.
  No celular vira folha que sobe de baixo. Editar usa o mesmo formulário e o mesmo modal de
  criar. Formulário inline numa página não é mais o padrão. Confirmações (excluir, arquivar)
  continuam fora desta regra.

## O front não calcula regra financeira

Totais, 50/30/20, parcelas por mês, saldos, comparação entre meses e indicadores vêm prontos da
API. O front só exibe, ordena, filtra e valida formato.

- Dinheiro em centavos ou no tipo do contrato; nunca somar em ponto flutuante.
- Formatar com `Intl.NumberFormat('pt-BR', { style: 'currency', currency: 'BRL' })`; nunca
  parsear texto formatado para calcular.
- Mês de referência vem da API; não derive de `new Date()`. Cuide do fuso ao formatar datas.
- Validar no formulário que os percentuais do 50/30/20 somam 100% é ok; quem decide é a API.
- Não invente valor ausente: distinga zero de "sem dados" ou "não configurado".

## Planejamento (#37)

- `src/pages/planning`: percentuais 50/30/20 (renda = soma das receitas, teto = necessidades + desejos) e receitas
  e grupo de cada categoria. Tudo passa pelo `ExpensesGateway`; ações usam `PlanningActions.run`,
  que recarrega e devolve `false` em erro (formulários só fecham no sucesso).
- Percentuais digitados viram pontos-base em `lib/percent.ts`; `formatUsage` mostra uso acima de 100%.

## Metas (#142)

- `src/pages/goals`: lista de metas do perfil ativo com progresso, nova meta, aportes manuais e arquivamento.
  Usa o `GoalsGateway` próprio (`goalsGateway.ts`); progresso, restante e status vêm da API.

## Mascote (#139, #140)

- `src/mascot`: catálogo (personagem, cor e pose → `/mascots/<personagem>/<cor>/<pose>.webp`, imagens em `public/mascots`
  geradas por `packages/mascots-3d`), `MascotImage` (respira devagar, desligado com reduced motion) `mascotGateway` e `Companion` (mascote em pose de apoio: metas e telas vazias; no Casal mostra a dupla).
- Escolha em Configurações (`pages/settings`); o `MoodCard` do dashboard mostra o humor vindo de `GET /v1/mood`.

## Configurações (#401, ADR 0071)

- `pages/settings/SettingsPage`: três abas controladas por `?aba=` (`dados`, `casal`, `preferencias`). Meus dados (`MyDataCard`: nome e senha em modal; e-mail só leitura) usa `AuthSession.updateName` e `changePassword`.
- A aba Casal reúne `SharedAccountPage` e `SettlementPage` (títulos de seção, sem título de aba); `/conta-compartilhada` e `/acerto-de-contas` só redirecionam para `?aba=casal` (`MovedToSettings`).

## Telas (spec, seção 5)

- Dashboard: resumo do mês, gráficos mensais, indicadores 50/30/20 (planejado, realizado,
  restante), despesas por categoria, por forma de pagamento, comparação entre meses, receitas e
  despesas. Gráficos com título, legenda, valores visíveis e descrição acessível; não dependa só
  de cor.
- Gráfico de barras com linha (`MonthlyBarsChart`) usa Recharts (ADR 0064); rosca (`DonutChart`) e
  `CountUp` são SVG/CSS próprios em `src/components/charts`. Em testes, `ResponsiveContainer` precisa de
  `offsetWidth`/`clientWidth` simulados (veja `charts.test.tsx`). A entrada anima pelas classes `chart-grow-x`, `chart-grow-y`, `chart-ring`,
  `chart-draw` e `chart-fade` de `index.css`, com escalonamento por `--i`. Toda animação
  respeita `prefers-reduced-motion`; os testes simulam movimento reduzido em `src/test/setup.ts`.
- Planilha financeira: data, descrição, categoria, forma de pagamento, valor total, parcela
  (n de N) e valor do mês, responsável, escopo pessoal/compartilhado. Busca, filtros,
  ordenação, paginação; confirmação em ações destrutivas. Em tela estreita, linhas viram cartões
  sem rolagem horizontal.
- Exportar o mês: botão "Exportar" na Planilha abre modal (`ExportMonthModal`) com colunas e prévia
  e baixa o CSV de todas as despesas do mês no perfil ativo, ignorando os filtros da tela. O CSV
  (`src/lib/csv.ts`) é feito para o Excel em português: UTF-8 com BOM, separador `;`, vírgula
  decimal, datas `dd/mm/aaaa`, quebras CRLF, e texto iniciado por `=`, `+`, `-` ou `@` ganha
  apóstrofo para não virar fórmula (valores monetários não). Receitas e importação ficam fora.
- Categorias: criar, editar, arquivar (não apagar se houver despesas), classificar no 50/30/20
  ou deixar sem classificação.
- Conta compartilhada: contexto ativo sempre visível; despesa compartilhada nunca somada duas
  vezes; respeite as permissões que a API informa (esconder botão não substitui a checagem do
  backend); estados de convite pendente, aceito, expirado, recusado e revogado.
- Lembretes são notificações locais do app mobile. Na web, no máximo a tela de preferências,
  se a API expuser.

## Integração com a API

- Use o cliente TypeScript gerado em `packages/api-contracts/typescript` (gerado por
  `generate.sh`; se ainda não existir, gere em vez de escrever tipos à mão). Nunca edite o
  cliente gerado.
- A API é chamada na mesma origem (`/v1/...`): proxy do Vite em dev e Pages Function em
  produção (ADR 0011). Tudo que começa com `VITE_` vai para o bundle e é público: nenhum segredo.
- Access token só em memória, na `AuthSession` (`src/auth`); refresh token no cookie `HttpOnly`
  dos endpoints `/v1/auth/web/*`; nunca `localStorage`/`sessionStorage`. Chamada autenticada
  passa por `session.authorized(...)`, que renova e repete em 401.
- Trate 401 (renovar sessão), 403, erro de validação, rede e servidor de forma distinta.
- Sem atualização otimista em escrita financeira, a não ser com rollback e idempotência.
- Sem `dangerouslySetInnerHTML` com dados do usuário; nada de dados financeiros em logs.

## Acessibilidade

HTML semântico (`button`, `a`, `label`), navegação por teclado, foco visível, contraste suficiente.

## Testes

Vitest para componentes e hooks novos: estados de carregamento, vazio e erro, navegação entre
meses, formulários e validação, exibição de valores e parcelas vindos da API, separação
pessoal/compartilhada. Sem rede real.

## Deploy

Cloudflare Pages, pelo workflow `web.yml` com filtro de paths. Variáveis por ambiente em GitHub
Secrets/Variables. Não mexa em DNS nem publique em produção sem pedido. Pasta nova fora de
`apps/web`? Ajuste os `paths` do workflow.

## Fechando a tarefa

1. Trabalhe numa branch `<tipo>/<nº da issue>-<titulo-curto>` (ex.: `feat/12-cadastro-despesa`)
   e abra o PR com o template preenchido. Detalhes em `CLAUDE.md`, seção "Branches e PRs".
2. Em `apps/web`: `npm run lint`, `npm run typecheck`, `npm test`, `npm run build`. Informe o
   resultado real; se não rodou, diga.
3. Rode o agente `web-reviewer` antes de abrir ou atualizar o PR.
4. Resuma arquivos alterados, comportamento novo e o que ficou pendente.
