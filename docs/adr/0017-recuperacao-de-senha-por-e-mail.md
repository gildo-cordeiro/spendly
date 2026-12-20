# 0017. Recuperação de senha por e-mail com token de uso único

- Status: Aceita
- Data: 2026-12-20

## Contexto

A #18 pede o fluxo "esqueci minha senha". O envio de e-mail já existe (ADR 0015) e os tokens
opacos já têm formato definido (ADR 0008).

## Decisão

- `POST /v1/auth/password-reset/request` responde sempre 202, exista ou não a conta, com
  intervalo mínimo de 1 minuto por conta. Conta não verificada também pode pedir.
- O token segue o ADR 0008: 32 bytes aleatórios, só o SHA-256 no banco (tabela
  `password_reset_tokens`), consumo atômico por `UPDATE` condicional. Vale 1 hora, e um pedido
  novo invalida o anterior.
- `POST /v1/auth/password-reset/confirm` troca a senha e revoga todas as sessões do usuário, o
  que invalida todos os refresh tokens. Access tokens já emitidos valem até vencer (15 min).
- O link aponta para a página `/redefinir-senha` da web (`PASSWORD_RESET_URL`, opcional).

## Alternativas consideradas

- Tabela única de tokens com tipo: mistura vida útil e limpeza de coisas diferentes.
- Marcar o e-mail como verificado ao redefinir: faz sentido, mas é outra decisão; fica fora.

## Consequências

- O limite por IP (#73) também deve cobrir o pedido de recuperação.
- Tokens vencidos ficam na tabela até uma limpeza periódica (junto da #74).
- O envio é síncrono no listener pós-commit (como a verificação de e-mail), então o pedido demora
  mais quando a conta existe e dá para enumerar contas pelo tempo de resposta. Torná-lo
  assíncrono, nos dois fluxos, fica para junto do limite por IP (#73).
- A troca de senha não marca o e-mail como verificado.
