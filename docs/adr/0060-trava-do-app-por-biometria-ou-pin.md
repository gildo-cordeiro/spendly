# 0060. Trava do app mobile por biometria ou PIN do celular

- Status: aceito
- Data: 2026-12-25
- Complementa: [0014](0014-modo-escuro-do-app-mobile.md)

## Contexto

O app abre direto, com os dados financeiros do casal. A issue #342 pede uma trava opcional. O Gildo aprovou o desenho em
2026-12-25 (digital, rosto ou PIN do celular, tempo configurável e possível de desligar).

## Decisão

- **Quem confirma é o aparelho** (`local_auth`): biometria, com PIN, padrão ou senha do próprio celular como alternativa.
  O Spendly não cria nem guarda PIN. Sem bloqueio de tela no celular, a trava não liga e a tela explica por quê.
- **Opcional e só neste aparelho:** `shared_preferences` (`spendly.app_lock.*`), desligada por padrão. Ligar e desligar pedem
  a confirmação do aparelho, para que quem pegar o celular desbloqueado não desligue a trava.
- **Quando trava:** ao abrir o app do zero e ao voltar depois do tempo escolhido (Imediato, 1, 5 ou 15 minutos; padrão
  1 minuto). Pausas de menos de 1 segundo (pedido de biometria ou de permissão do sistema) não contam como sair do app.
- **A tela de trava cobre o `Navigator`** (`MaterialApp.builder`), então o que for aberto de fora (toque em lembrete,
  revisão, avisos do casal, atalhos da tela inicial) já navega por baixo e só aparece depois do desbloqueio.
- **Tela opaca em "apps recentes":** com a trava ligada, `FLAG_SECURE` na janela (canal `app.spendly/screen_protection`);
  efeito colateral aceito: sem captura de tela (a tela Segurança avisa).
- **Tela de trava de verdade:** o conteúdo por baixo fica fora do leitor de tela, perde o foco do teclado e o botão voltar não fecha a trava.
- **Novo login:** sair da conta libera a trava; ela volta a valer na próxima vez que o app abrir ou voltar depois do tempo.
- **Saída:** "Sair da conta" na tela de trava, para quem perder o acesso. Sem sessão, não há o que proteger e a trava não aparece.
- Android: `MainActivity` passa a `FlutterFragmentActivity` e os temas herdam de AppCompat (exigências do `local_auth`);
  permissão `USE_BIOMETRIC`.

## Consequências

Nenhuma regra financeira muda e a API não é tocada. A trava não protege contra quem sabe o PIN do celular, por escolha.
