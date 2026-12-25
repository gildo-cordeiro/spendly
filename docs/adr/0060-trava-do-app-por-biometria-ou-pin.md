# 0060. Trava do app mobile por biometria ou PIN do celular

- Status: aceito
- Data: 2026-12-25
- Complementa: [0014](0014-modo-escuro-do-app-mobile.md)

## Contexto

O app abre direto, com os dados financeiros do casal. A issue #342 pede uma trava opcional. O Gildo aprovou o desenho em
2026-12-25 (digital, rosto ou PIN do celular, possível de desligar; em 2026-12-25 ele dispensou a tela de ajustes e fixou o tempo em 5 minutos).

## Decisão

- **Quem confirma é o aparelho** (`local_auth`): biometria, com PIN, padrão ou senha do próprio celular como alternativa.
  O Spendly não cria nem guarda PIN. Sem bloqueio de tela no celular, a trava não liga e a tela explica por quê.
- **Opcional e só neste aparelho:** `shared_preferences` (`spendly.app_lock.*`), desligada por padrão. Ligar e desligar pedem
  a confirmação do aparelho, para que quem pegar o celular desbloqueado não desligue a trava. É uma chave "Pedir biometria
  ou PIN" em Configurações; não há tela própria de Segurança.
- **Convite único:** depois do login, na primeira vez em que o app abre com a trava desligada e o celular com bloqueio de
  tela, uma folha pergunta "Proteger o Spendly com a digital?" (Ativar / Agora não). Qualquer resposta marca o convite como
  mostrado e ele não volta (`spendly.app_lock.invited`).
- **Quando trava:** ao abrir o app do zero e ao voltar depois de 5 minutos fora, tempo fixo (o Gildo dispensou a escolha em
  2026-12-25). A guarda `busy` ignora a ida e volta do próprio pedido de biometria.
- **A tela de trava cobre o `Navigator`** (`MaterialApp.builder`), então o que for aberto de fora (toque em lembrete,
  revisão, avisos do casal, atalhos da tela inicial) já navega por baixo e só aparece depois do desbloqueio.
- **Conteúdo escondido em "apps recentes":** com a trava ligada, `Activity.setRecentsScreenshotEnabled(false)` no Android 13+
  (canal `app.spendly/screen_protection`). Não usa `FLAG_SECURE`, que bloqueava as capturas de tela; o Gildo pediu para
  liberar os prints em 2026-12-25. Antes do Android 13 o conteúdo pode aparecer em apps recentes (limitação aceita).
- **Tela de trava de verdade:** o conteúdo por baixo fica fora do leitor de tela, perde o foco do teclado e o botão voltar não fecha a trava.
- **Novo login:** sair da conta libera a trava; ela volta a valer na próxima vez que o app abrir ou voltar depois do tempo.
- **Saída:** "Sair da conta" na tela de trava, para quem perder o acesso. Sem sessão, não há o que proteger e a trava não aparece.
- Android: `MainActivity` passa a `FlutterFragmentActivity` e os temas herdam de AppCompat (exigências do `local_auth`);
  permissão `USE_BIOMETRIC`.

## Consequências

Nenhuma regra financeira muda e a API não é tocada. A trava não protege contra quem sabe o PIN do celular, por escolha.
