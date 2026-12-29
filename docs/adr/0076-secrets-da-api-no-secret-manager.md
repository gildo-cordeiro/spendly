# 0076. Secrets da API em execução no Secret Manager

- Status: aceito
- Data: 2026-12-29
- Issues: #413
- Complementa: [0009](0009-autenticacao-propria-com-jwt-e-refresh-rotativo.md), [0015](0015-envio-de-email-pelo-brevo.md)

## Contexto

O deploy gravava `JWT_SECRET` e `BREVO_API_KEY` como variáveis de ambiente do Cloud Run, a partir do GitHub Secrets. O
valor ficava em texto na configuração do serviço e trocá-lo exigia mexer no GitHub e publicar de novo. O projeto tem
orçamento zero, e o Secret Manager gratuito cobre 6 versões ativas e 10 mil acessos por mês.

## Decisão

- `JWT_SECRET` (`jwt-secret`) e `BREVO_API_KEY` (`brevo-api-key`) passam a poder vir do Secret Manager, referenciados no
  Cloud Run por `secrets:`, com leitura só para a conta de serviço de execução.
- O deploy verifica se cada secret existe. Existindo, usa o Secret Manager e remove a variável de ambiente antiga do
  serviço; não existindo, continua com o GitHub Secrets. A migração não depende da ordem entre o merge e o cadastro.
- Ficam no GitHub Secrets o que o CI também usa: `DB_*` (backup, ADR 0074) e `PROXY_SHARED_SECRET` (build da web), além
  das credenciais de deploy, Cloudflare e APK. Mover estes duplicaria o valor e a rotação.

## Consequências

- Duas versões ativas em regime normal, três durante uma troca. Ao trocar um valor, destruir a versão antiga.
- A conta de deploy precisa de leitura sobre os secrets para a verificação; sem ela o deploy cai no GitHub Secrets.
- Quem rotaciona passa a fazer no console do Google Cloud (nova versão e novo deploy), não mais no GitHub.
