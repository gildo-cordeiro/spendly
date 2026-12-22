# Spendly Mobile

App Flutter (Android). O APK é gerado pelo workflow `mobile` e fica disponível como
artefato da execução no GitHub Actions, depois do merge na `main`
(ou rodando o workflow manualmente numa branch). Nos PRs o workflow só valida:
formatação, análise e testes.

Comandos em [docs/development.md](../../docs/development.md#mobile-appsmobile).

- Tema e cores: `lib/app/theme/`.
- `applicationId`: `app.spendly.spendly`.
- Regras financeiras ficam na API; aqui só exibição e validação de formato.
