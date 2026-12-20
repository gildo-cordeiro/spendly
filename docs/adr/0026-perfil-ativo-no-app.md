# 0026. Perfil ativo (Pessoal / Casal) no app e na web

- Status: Aceita
- Data: 2026-12-20

## Contexto

A API separa os registros por perfil (`profile=PERSONAL|COUPLE`, ADR 0023). O app precisa deixar a pessoa alternar
entre os dois, aceitar convites e sair da conta compartilhada (#45), sem espalhar o perfil por todas as telas.

## Decisão

- O `ExpenseRepository` guarda o perfil ativo e o envia em toda chamada de despesas, categorias, receitas, orçamento,
  planejamento e resumo. Trocar o perfil dispara `changes`, e as telas que já ouvem esse fluxo recarregam sozinhas.
- `ProfileCubit` (acima do `HomeShell`) carrega a conta compartilhada, guarda se o Casal está selecionado e informa o
  perfil ao repositório. Sem conta, o app continua pedindo o perfil pessoal e mostra o convite no lugar das abas.
- O seletor Pessoal / Casal fica no topo do `HomeShell` e substitui o filtro Tudo / Pessoais / Compartilhadas.
- Convidar cria a conta, se ainda não existe, e envia o convite; aceitar exige colar o link ou código do e-mail
  (sem deep link, como na recuperação de senha); sair pede confirmação.

## Alternativas consideradas

- Passar o perfil como parâmetro de cada cubit: repete a mesma regra em todas as telas.
- Um repositório por perfil: duplica a fiação e o fluxo de `changes`.

## Consequências

Toda tela nova que fala com a API herda o perfil ativo. O recorte "quem registrou" vem de `byRegistrant` no resumo
(#134) e aparece só no perfil Casal, no app (`SummaryPage`) e na web. O `HomeShell` remonta as abas ao trocar de perfil, então o card nunca mostra dados do outro perfil.

## Web (#46)

- `ProfileProvider` (dentro do `AppLayout`) carrega a conta compartilhada e guarda o perfil escolhido em
  `sessionStorage` (`spendly.profile`); o perfil efetivo só é Casal se há conta.
- O gateway de despesas recebe o perfil e um middleware acrescenta `?profile=COUPLE` a toda chamada, exceto às de
  conta; as telas refazem as consultas porque o conteúdo é remontado quando o perfil muda.
- O seletor fica na barra lateral; sem conta, Casal mostra o convite no lugar das telas.
- `/conta-compartilhada` lista pessoas e convites, convida (só com vaga) e sai com confirmação; `/convite` aceita ou
  recusa colando o link ou código, sem deep link.
