# 0041. Importar despesas das notificações do banco (Android)

- Status: aceito
- Data: 2026-12-21

## Contexto

Registrar cada compra à mão é o maior atrito do app (issue #223). Os bancos já avisam cada compra por notificação.

## Decisão

- Só Android: o iOS não deixa um app ler notificações de outros apps.
- O app usa um `NotificationListenerService` (pacote `notification_listener_service`, MIT) e o usuário libera o
  "Acesso a notificações" nas configurações do aparelho. Nada sai do celular: o texto é lido e interpretado no app.
- Só os bancos escolhidos pelo usuário são lidos (hoje Itaú, `com.itau`, e Nubank, `com.nu.production`; no Itaú, também o Pix enviado).
- Uma notificação vira um rascunho ("Para revisar") guardado em `shared_preferences`, com valor, estabelecimento, data e
  final do cartão quando houver. O rascunho não é despesa: o usuário toca, o formulário abre preenchido e a despesa é
  salva pela API como qualquer outra. Valor em centavos inteiros, sem ponto flutuante.
- Nada vira despesa sozinho: o rascunho fica fora de totais e orçamento até o usuário confirmar no formulário.
- Havendo rascunhos, um lembrete local único às 20h (America/Fortaleza) avisa para revisar; sem rascunhos ele é cancelado.
- Notificações já vistas ficam registradas (até 300) para que um rascunho descartado não volte ao reler as notificações
  ativas.
- O interpretador (`PurchaseParser`) é genérico: exige palavra de compra, descarta entradas (recebido, estorno,
  depósito) e lê `R$ 0,00` e `em <estabelecimento>`. Os textos reais de cada banco ainda precisam ser confirmados.

## Consequências

- O pacote só entrega notificações enquanto o app está em memória. Com o app fechado, a compra é recuperada ao abrir
  se a notificação ainda estiver na bandeja. Um serviço nativo próprio resolveria, ao custo de mais código Kotlin.
- Cada banco pode mudar o texto; o formato fica isolado no `PurchaseParser` e coberto por testes.
- APK instalado fora da loja pode exigir "Permitir configurações restritas" antes de liberar o acesso.
