# 0025. Convites da conta compartilhada por e-mail com aceite explícito

- Status: Aceita
- Data: 2026-12-20

## Contexto

A conta compartilhada do casal (ADR 0023) precisa de um segundo integrante, convidado por e-mail via Brevo, sem
expor quem tem conta e sem que ninguém seja colocado na conta sem aceitar (#41).

## Decisão

- `shared_account_invitations` guarda o convite com o e-mail normalizado, o hash SHA-256 do token (o token em si
  só vai no e-mail), a validade (7 dias, configurável) e o status `PENDING`, `ACCEPTED`, `DECLINED` ou `CANCELED`.
  Um índice único permite no máximo um convite pendente por conta; um novo convite cancela o anterior, e há
  intervalo mínimo de 1 minuto entre convites (`INVITATION_TOO_SOON`).
- Qualquer integrante convida, lista e cancela. A conta tem no máximo duas pessoas (`SHARED_ACCOUNT_FULL`).
- A resposta ao convidar é igual exista ou não conta com o e-mail, e o e-mail sai sempre, depois do commit, como
  nos demais e-mails (ADR 0008). A falha do envio é registrada no log, sem derrubar o convite.
- O link leva à página `/convite?token=...` da web (`INVITATION_URL`, opcional). Quem não tem conta cria uma com
  o mesmo e-mail e então responde.
- Ver, aceitar e recusar (`/inspect`, `/accept`, `/decline`) exigem login com o e-mail convidado; qualquer outro
  caso (token errado, outro e-mail, expirado, já usado) responde o mesmo `INVALID_INVITATION`. O token vai no
  corpo, não na URL, para não aparecer em logs. O aceite é explícito: só o `POST /accept` coloca a pessoa na conta,
  e usa o convite de forma atômica (uma vez só).
- Quem já está numa conta não aceita outro convite (`ALREADY_IN_SHARED_ACCOUNT`).

- Como nos demais e-mails (ADR 0008), o envio é síncrono, depois do commit, e uma falha só vai para o log;
  o convite pode então ser reenviado após o intervalo mínimo. Limite diário de convites e envio assíncrono ficam
  como evolução, junto do limite por IP (#73).

## Alternativas consideradas

- Entrar direto ao abrir o link: sem aceite explícito, e qualquer pessoa com o link entraria.
- Responder 404 para e-mail sem conta: revelaria quem usa o Spendly.

## Consequências

O e-mail convidado precisa coincidir com o da conta de quem aceita. A tela de convite da web e do app vêm nas
issues #45 e #46.
