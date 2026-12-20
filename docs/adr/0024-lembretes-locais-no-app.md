# 0024. Lembretes de despesas como notificações locais agendadas no app

- Status: Aceita
- Data: 2026-12-20

## Contexto

O app deve lembrar cada pessoa de registrar as despesas do dia (#39). A decisão da spec é usar notificações
locais, sem backend: cada integrante configura os seus, e o FCM só entra depois para avisos entre o casal (#47).

## Decisão

- `flutter_local_notifications` com `timezone`, fuso fixo `America/Fortaleza` (o mesmo fuso que a API usa para
  "hoje"). As configurações (ligado, horário, frequência) ficam em `shared_preferences`, só no aparelho.
- Frequências: todos os dias (uma notificação repetida por horário), dias úteis (cinco, uma por dia da semana) e
  uma vez por semana (domingo). Cada mudança cancela tudo e reagenda; ao abrir o app o agendamento é refeito
  a partir do que está guardado.
- Agendamento inexato (`inexactAllowWhileIdle`): evita a permissão de alarme exato, que exige aprovação da loja,
  e o lembrete diário não precisa de precisão de minuto. O receiver de boot recoloca os lembretes após reiniciar.
- A permissão `POST_NOTIFICATIONS` (Android 13+) é pedida só ao ligar o lembrete, na tela Lembretes, junto com o
  motivo. Se negada, o lembrete fica desligado e a tela explica como liberar nas configurações do aparelho.
- Tocar na notificação abre o formulário de nova despesa, também com o app fechado; se a sessão ainda está
  sendo restaurada, a abertura espera o login.
- A mensagem é fixa em pt-BR: "Não esqueça de registrar suas despesas de hoje no Spendly."
- O plugin exige `compileSdk` 37 e desugaring de bibliotecas Java no Gradle do app.

## Alternativas consideradas

- Alarme exato: pontual demais para o caso e exige permissão especial.
- Lembrete pelo servidor (push): precisa de FCM e de guardar preferência no backend, fora do orçamento zero desta fase.

## Consequências

O lembrete não depende de internet nem de conta. Fabricantes que matam apps em segundo plano podem atrasar a
notificação; o agendamento inexato aceita esse atraso. Não há lembrete no iOS (o app é só Android).
