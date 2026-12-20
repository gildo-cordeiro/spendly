# 0015. Enviar e-mails pela API transacional do Brevo

- Status: Aceita
- Data: 2026-12-20

## Contexto

A #16 deixou o envio atrás da interface `EmailSender`, com uma implementação que só registra no
log (ADR 0008). A #15 liga o envio real. O orçamento é zero: o plano gratuito do Brevo permite
300 e-mails por dia.

## Decisão

- `BrevoEmailSender` chama `POST /v3/smtp/email` do Brevo com `RestClient`, sem SDK, com
  timeout de 5 s na conexão e 5 s na leitura. Qualquer erro vira exceção, que o listener já registra sem desfazer o cadastro.
- A escolha da implementação fica em `EmailConfig`: com `BREVO_API_KEY` usa o Brevo (exige
  `BREVO_SENDER_EMAIL`); sem ela, volta ao log e avisa na subida. Assim `local`, testes e
  ambientes sem conta continuam funcionando.
- A chave é secret do GitHub; o remetente é variable.
- **Conta com e-mail não verificado continua podendo logar** (decisão do Gildo, revista nesta
  issue). A resposta segue trazendo `user.emailVerified`.

## Alternativas consideradas

- SDK oficial do Brevo: dependência a mais para uma chamada só.
- SMTP do Brevo: exige configurar mail starter e é mais difícil de testar e de dar timeout.

## Consequências

- Falta limite por IP em cadastro e reenvio (#73) para proteger a cota diária.
- O envio é síncrono no listener pós-commit; se a latência incomodar, torná-lo assíncrono.
- Recuperação de senha e convites reaproveitam o mesmo `EmailSender`.
