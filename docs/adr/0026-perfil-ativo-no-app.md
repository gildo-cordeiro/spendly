# 0026. Perfil ativo (Pessoal / Casal) no app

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

Toda tela nova que fala com a API herda o perfil ativo. O recorte "quem registrou" no resumo do casal depende de um
campo da API que ainda não existe e fica para depois.
