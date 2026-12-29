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

- `DB_PASSWORD` (`db-password`), `JWT_SECRET` (`jwt-secret`), `BREVO_API_KEY` (`brevo-api-key`) e `PROXY_SHARED_SECRET`
  (`proxy-shared-secret`) passam a poder vir do Secret Manager, referenciados no
  Cloud Run por `secrets:`, com leitura só para a conta de serviço de execução.
- O deploy verifica se cada secret existe. Existindo, usa o Secret Manager e remove a variável de ambiente antiga do
  serviço; não existindo, continua com o GitHub Secrets. A migração não depende da ordem entre o merge e o cadastro.
- `DB_PASSWORD` (backup, ADR 0074) e `PROXY_SHARED_SECRET` (build da web) também são usados pelo CI e continuam no
  GitHub Secrets: o valor existe nos dois lugares e uma troca precisa ser feita nos dois. `DB_URL`, `DB_USERNAME`, as
  credenciais de deploy, do Cloudflare e do APK ficam só no GitHub.

## Consequências

- Quatro versões ativas em regime normal, cinco durante uma troca (limite grátis: 6). Ao trocar um valor, destruir a versão antiga.
- A conta de deploy precisa de leitura sobre os secrets para a verificação; sem ela o deploy cai no GitHub Secrets.
- Quem rotaciona passa a fazer no console do Google Cloud (nova versão e novo deploy), não mais no GitHub.
