# 0053. Avisos do casal por FCM

- Status: aceito
- Data: 2026-12-24
- Complementa: [0023](0023-conta-compartilhada-e-registros-pessoais.md), [0024](0024-lembretes-locais-no-app.md)

## Contexto

Os lembretes do ADR 0024 são locais: cada aparelho avisa só a si mesmo. Quando um do casal lança algo no perfil
Casal, o outro só descobre ao abrir o app. A issue #47 reservou o FCM para esses avisos entre os dois. O Gildo
aprovou o desenho em 2026-12-24.

## Decisão

- **Quando avisa:** despesa nova, receita nova e fatura marcada como paga, sempre no perfil Casal e só para a outra
  pessoa. Nada do perfil Pessoal gera aviso, nem o que a própria pessoa lançou. Desfazer o pagamento não avisa.
- **Lote:** tudo o que a mesma transação registra para a mesma pessoa vira um aviso só ("Jennifer lançou 14 compras
  no Casal"). O `CoupleActivityRecorder` junta os eventos da transação e só envia depois do commit.
- **Preferências por usuário** (V33, `couple_alert_settings`): liga/desliga geral, despesa, receita, fatura e mostrar
  o valor. Sem linha salva, tudo vale ligado. Ficam na API porque quem decide é o destinatário, e o app dele pode
  estar fechado.
- **Aparelhos** (V33, `device_tokens`): o app registra o token do FCM em `PUT /v1/account/devices` e o remove no
  logout (`DELETE`). Um token pertence a um só usuário. Token que o FCM recusa com 404 (`UNREGISTERED`) é apagado.
- **Envio:** a API chama a API HTTP v1 do FCM (`POST /v1/projects/{id}/messages:send`) com o token de acesso da conta
  de serviço do Cloud Run (Application Default Credentials, escopo `firebase.messaging`). Sem chave baixada. O envio
  roda logo depois do commit, ainda dentro da requisição (no Cloud Run a CPU fica limitada depois da resposta, então
  uma thread em segundo plano não seria confiável), e uma falha nunca desfaz o lançamento nem o atrasa além do
  timeout de 5 s do cliente HTTP.
- **Toque no aviso:** abre o app já no perfil Casal, também com o app fechado (`onMessageOpenedApp` e
  `getInitialMessage`); se a sessão ainda não voltou, espera o login.
- **Sem `FCM_PROJECT_ID`** a API só registra o aviso no log, como o e-mail sem Brevo.
- **Mensagem de notificação** (título e texto prontos, canal `couple_alerts`): o Android a exibe sozinho com o app
  fechado, sem código Dart em segundo plano.
- **Configuração do Firebase no app** por `--dart-define` (`FIREBASE_API_KEY`, `FIREBASE_APP_ID`,
  `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID`), guardados como Variables do GitHub. São identificadores do
  cliente, não segredos, e a chave de API é restrita ao app Android no Google Cloud. Sem eles, o app não liga o FCM e
  a tela avisa que o recurso está indisponível. Assim não há `google-services.json` nem plugin do Google no Gradle.
- **Custo:** o FCM é um produto sem custo, no plano Spark ou no Blaze (o projeto spendly-517616 já tem faturamento, então fica no Blaze, e o FCM não gera cobrança). Orçamento zero preservado.

## Consequências

- Cada aparelho precisa do APK novo e da permissão de notificações do Android 13+.
- Os avisos de despesas geradas sozinhas (fixas do mês) não existem; só o que uma pessoa lança.
- O envio dentro da requisição segura a conexão do banco até o fim do envio (no máximo alguns segundos com o FCM
  lento) e atrasa quem lança; troca consciente por causa da CPU do Cloud Run e do pool pequeno só com 2 usuários.
- Com o valor ligado (padrão), descrição e valor aparecem na tela de bloqueio do par.
- O texto do aviso passa pelo Google. Por isso há a opção de esconder o valor.
