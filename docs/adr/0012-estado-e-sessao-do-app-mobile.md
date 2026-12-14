# 0012. Usar Cubit (flutter_bloc) para estado e DI e guardar a sessão do app no Keystore

- Status: Aceita
- Data: 2026-12-14

## Contexto

Com o login (issue #19), o app passa a ter estado compartilhado entre telas: quem está logado,
a sessão a renovar e formulários que falam com a API. Os ADRs [0004](0004-cliente-da-api-no-app-mobile.md)
e [0006](0006-navegacao-do-app-mobile.md) deixaram gerência de estado e injeção de dependência
para a primeira feature que usasse a API. O app usa o fluxo original de autenticação da API
([ADR 0009](0009-autenticacao-propria-com-jwt-e-refresh-rotativo.md)), com o refresh token no
corpo; a web usa cookie só por ser navegador ([ADR 0011](0011-sessao-da-web-com-cookie-e-proxy.md)).

## Decisão

- **Estado com Cubit** (`flutter_bloc`). Cada tela ou fluxo tem um Cubit com estados explícitos
  (`equatable`); a `SessionCubit` diz se a sessão está restaurando, indisponível, deslogada ou
  logada. Testes de Cubit com `bloc_test`.
- **DI pelo próprio `flutter_bloc`**: repositórios entram com `RepositoryProvider` no topo do
  app (`SpendlyApp`) e os Cubits com `BlocProvider` na tela. Sem `get_it` nem gerador de código.
- **`AuthRepository`** (`lib/core/auth/`) é o dono da sessão: access token só em memória, refresh
  token no `RefreshTokenStore`, um refresh por vez (reusar um token já trocado encerra a sessão),
  renovação 30 s antes de vencer e, em 401, uma renovação e uma nova tentativa. Expõe
  `userChanges`, que a `SessionCubit` segue. Chamadas autenticadas de outras features passam por
  `AuthRepository.authorized`.
- Login e logout abrem uma nova "geração" da sessão; respostas de refresh ou de conta que chegam
  depois disso são descartadas, para um logout nunca ser desfeito por uma resposta atrasada.
- **Refresh token no Keystore** com `flutter_secure_storage`. `android:allowBackup="false"`, porque
  um backup restaurado em outro aparelho não abre com a chave do Keystore original. Se o
  Keystore falhar (chave invalidada ou corrompida), o token é apagado e o app abre deslogado, em
  vez de travar.
- Ao abrir o app, um refresh restaura a sessão. Sem rede, a sessão fica "indisponível" com opção de
  tentar de novo; só um 401 da API desloga.
- A troca entre login e app é feita pela `SessionCubit` na raiz, sem rotas nomeadas; quando o
  estado muda de tipo, as telas abertas por cima são fechadas.

## Alternativas consideradas

- Provider com `ChangeNotifier`: menos código, mas sem estados explícitos nem `bloc_test`.
- Riverpod: bom para DI, mas outra forma de pensar e geração de código opcional que o projeto
  não precisa agora.
- Estado à mão (`InheritedWidget` e `ValueNotifier`): zero dependência, mais código próprio
  conforme o app cresce.
- Guardar também o access token: evitaria um refresh ao abrir o app, mas deixaria em disco um
  token que vale 15 minutos sem ganho real.

## Consequências

- Features novas seguem o mesmo desenho: repositório em `lib/core/` ou na feature, Cubit por tela,
  `BlocProvider` na página.
- Abrir o app sempre custa um refresh; sem rede o usuário vê a tela de indisponível em vez dos
  dados (não há modo offline).
- A confirmação de e-mail continua pelo link do e-mail, que abre a web; o app mostra um aviso com
  reenvio e "Já confirmei", que consulta `GET /v1/account`.
