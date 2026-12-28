---
name: spendly-mobile
description: Implementa e mantém o app mobile do Spendly em apps/mobile (Flutter, Android). Use para telas, navegação inferior, formulário de despesa, resumo mensal, planilha do mês, categorias, conta compartilhada, integração com a API, lembretes locais, tema e o build do APK no GitHub Actions.
---

# Spendly — App mobile (apps/mobile)

Leia o `CLAUDE.md` da raiz antes de começar: ele prevalece sobre esta skill. Produto e decisões
em `docs/architecture.md`; comandos em `docs/development.md`.

## Antes de escrever código

1. Feature nova só com o ok explícito do Gildo. Proponha um plano curto e espere.
2. Orçamento zero: nenhum pacote ou serviço pago.
3. Navegação: `NavigationBar` + `IndexedStack` em `lib/app/home/`, sem pacote de rotas
   ([ADR 0006](../../../docs/adr/0006-navegacao-do-app-mobile.md)).
4. Estado e DI: Cubit (`flutter_bloc`) por tela, repositórios por `RepositoryProvider` e sessão no
   `AuthRepository`; chamadas autenticadas passam por `AuthRepository.authorized`
   ([ADR 0012](../../../docs/adr/0012-estado-e-sessao-do-app-mobile.md)).

## Stack e convenções

- Flutter (Android). Importe `package:material_ui/material_ui.dart`, não `flutter/material.dart`.
- Cores e estilos só por `lib/app/theme/`. Em widgets use `context.palette` (`SpendlyPalette`,
  clara e escura); `SpendlyColors` é para o tema. Nada de `Color(0x...)` em widgets
  (ADR 0014). Não use lilás claro para texto pequeno sobre branco.
- Textos visíveis em pt-BR, prontos para l10n. Código e identificadores em inglês.
- Organização: `lib/app/` (app, casca de navegação, tema e design system em `ui/`),
  `lib/core/` (API, datas, formatação) e `lib/features/<feature>/` (telas). Não reorganize o
  que existe sem motivo.

## Aparelhos Android (barra de navegação, gestos e fontes)

O Android desenha o app de borda a borda: a barra de 3 botões ou a de gestos cobre o que ficar na
base da tela. Vale para qualquer aparelho, inclusive os da Jenny e do Gildo.

- Tela empilhada (Scaffold sem `bottomNavigationBar`): o `body` fica em `SafeArea(top: false)`.
  `ListView` com `padding` explícito não soma a barra sozinho.
- Folha (`showModalBottomSheet`): o conteúdo fica em `SafeArea`, principalmente com
  `isScrollControlled: true` e botão no fim. `useSafeArea` só trata o topo.
- Botão fixo no rodapé também vai dentro do `SafeArea`; FAB não pode cobrir o último item
  (reserve espaço no fim da lista).
- Abas da `HomeShell` já têm a barra tratada pela `NavigationBar`; não duplique.
- Fonte ampliada e telas estreitas (ex.: Poco X6 com letra grande): valores em dinheiro ficam em
  uma linha (`FittedBox(fit: BoxFit.scaleDown)`, `maxLines: 1`) para o "R$" não quebrar do número;
  rótulos da barra de baixo limitam a escala do texto (`MediaQuery.withClampedTextScaling`) para
  que os quatro nomes tenham o mesmo tamanho e caibam.
- Teste conteúdo longo com fonte grande (`textScaler`) e tela baixa, e confira o fim da rolagem.

## O app não calcula regra financeira

Totais, 50/30/20, distribuição de parcelas, saldo e indicadores vêm prontos da API. O app só
exibe, ordena, filtra e valida formato (campo obrigatório, valor positivo, número de parcelas).

- Dinheiro em centavos (`int`) ou no tipo do contrato; nunca `double` para somar.
- Formatar BRL com locale `pt_BR`; nunca usar texto formatado como entrada de cálculo.
- Mês de referência vem da API; não derive de `DateTime.now()` para totais.
- Mostre valor total da compra e valor da parcela separados, com "parcela n de N".
- Pessoal e compartilhada visualmente distintas, com o responsável quando a API informar.
  Despesa compartilhada nunca aparece somada duas vezes.
- Distinga zero de "sem dados" ou "não configurado".

## Telas (spec, seção 4)

Navegação inferior com três destinos: Tarefas (esquerda, registro rápido de despesas; abre em hoje e navega por dia com setas ou deslizando, via `/v1/expenses/daily?date=`; no dia em que vence a fatura, as compras daquele cartão viram uma linha "Fatura" (de `/v1/cards/invoices`) que abre as compras e paga a fatura inteira; compras feitas no dia que vencem depois ficam separadas),
Resumo (centro, destino padrão) e Planilha mensal (direita, todas as despesas do mês com
filtros, pagamentos e parcelas). Mês e ano sempre visíveis, com navegação entre meses.
O Resumo segue a especificação funcional (doc "Tela Resumo"): orçamento do mês, receitas e despesas, atenção neste mês, mascote e compromissos do próximo mês, tudo
vindo da API; a tela Planejamento (aberta pelo Resumo) edita os percentuais do 50/30/20 (renda = soma das receitas) e as receitas.
Formulário de despesa compacto. Trate carregamento, vazio, erro, rede lenta/offline e sucesso.

## Metas (#142)

Tela Metas aberta pelo menu da conta: `lib/features/goals` (lista, detalhe com aportes manuais, formulário).
As chamadas de metas ficam no `ExpenseRepository`, que já segue o perfil ativo; progresso e status vêm da API.

## Mascote (#138, #140)

Configurações (#401, ADR 0070) é uma lista por seções (Conta, Casal, Preferências, Segurança e dados); `features/account/MyDataPage` edita nome e senha em folhas e o topo do menu da conta leva a ela. Conta compartilhada e Acerto de contas abrem por Configurações.

`lib/features/mascot`: catálogo (personagem, cor e pose → `assets/mascots/<personagem>/<cor>/<pose>.webp`, geradas por
`packages/mascots-3d`), `MascotImage` (respira devagar; parado com `disableAnimations`), tela de escolha (menu da conta) e
`MoodCard` no Resumo. O humor vem de `GET /v1/mood`; sem humor o cartão some. No perfil Casal aparecem os dois mascotes. `Companion` mostra o mascote em pose de apoio (metas, telas vazias) e o `MoodCard` convida a escolher o mascote enquanto não há escolha.

## Integração com a API

- Use o cliente Dart gerado em `packages/api-contracts/dart` (gerado por `generate.sh`; se ainda
  não existir, gere em vez de escrever modelos JSON à mão). Nunca edite o cliente gerado.
- Um cliente configurado: URL por ambiente (`--dart-define`), timeouts, renovação de token,
  mapeamento de erros (401, 403, validação, rede, servidor).
- Access e refresh token só em armazenamento seguro (Keystore, ex. `flutter_secure_storage`);
  nunca em `SharedPreferences`, logs ou `print`.
- Evite envio duplicado de escrita (botão desabilitado durante o envio, idempotência da API).
- Não invente sincronização offline; se precisar, proponha e documente antes.

## Lembretes

Notificações locais com `flutter_local_notifications`, sem backend. Opcionais e individuais
(na conta compartilhada, cada integrante configura os seus). Explique antes de pedir a permissão;
trate desativado, permissão negada, agendado e reagendado. Agende e cancele de forma idempotente.
Tocar na notificação abre a tela de adicionar despesa.

## Qualidade

- Widgets `const` quando possível; `build` sem efeitos colaterais; checar `mounted` após `await`;
  `dispose` de controllers, streams e timers.
- Acessibilidade: `Semantics`/labels em ícones clicáveis, alvos de 48dp, texto escalável.
- Testes em `apps/mobile/test`: widget test para lógica nova de UI e estados da tela; testes de
  formatação e validação; repositórios com fakes. Sem rede real.

## Build e CI

O workflow `mobile.yml` gera o APK com filtro de paths. Assinatura e segredos só em GitHub
Secrets; nunca commitar keystore. Publicar release só quando pedido. Pasta nova fora de
`apps/mobile`? Ajuste os `paths` do workflow.

## Fechando a tarefa

1. Trabalhe numa branch `<tipo>/<nº da issue>-<titulo-curto>` (ex.: `feat/12-cadastro-despesa`)
   e abra o PR com o template preenchido. Detalhes em `CLAUDE.md`, seção "Branches e PRs".
2. Em `apps/mobile`: `dart format .`, `flutter analyze`, `flutter test` (e `flutter build apk`
   se mexeu em build). Informe o resultado real; se não rodou, diga.
3. Rode o agente `mobile-reviewer` antes de abrir ou atualizar o PR.
4. Resuma arquivos alterados, comportamento novo e o que ficou pendente.
