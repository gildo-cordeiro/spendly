# Arquitetura

O Spendly é uma plataforma de finanças pessoais e de casal, com app mobile, app web e uma
API própria que concentra todas as regras de negócio. Mobile e web nunca calculam regras
financeiras por conta própria: consomem a API.

```
 ┌──────────────┐   ┌──────────────┐
 │ apps/mobile  │   │   apps/web   │
 │  Flutter     │   │ React + TS   │
 │  (APK)       │   │ (CF Pages)   │
 └──────┬───────┘   └──────┬───────┘
        │   HTTPS + JWT    │
        └────────┬─────────┘
          ┌──────▼───────┐        ┌──────────────┐
          │  apps/api    │───────▶│  Postgres    │
          │ Spring Boot  │  JDBC  │  (Supabase)  │
          │ (Cloud Run)  │        └──────────────┘
          └──────┬───────┘
                 │ API HTTP
          ┌──────▼───────┐
          │    Brevo     │ e-mails transacionais
          └──────────────┘
```

## Restrição principal: orçamento zero

Só usamos serviços com plano gratuito suficiente para o uso previsto. Qualquer serviço
novo precisa mostrar o plano gratuito e o que acontece ao atingir o limite.

## Decisões em vigor

Decisões confirmadas em 2026-12-13. As que ainda não têm ADR ganham um quando forem
implementadas (ver [processo](adr/README.md)).

| Área | Decisão |
|---|---|
| Repositório | Monorepo público no GitHub, deploys separados com filtro de paths ([ADR 0002](adr/0002-monorepo-com-deploys-independentes.md)) |
| Backend | Spring Boot em Kotlin (JVM 21), Gradle com Kotlin DSL, no Google Cloud Run (escala a zero). Migrações com Flyway, Hibernate em `validate` ([ADR 0010](adr/0010-api-em-kotlin-com-gradle.md)) |
| Banco | Postgres no Supabase gratuito, usado só como banco. Workflow a cada 3 dias chama `GET /health` (que consulta o banco) para o projeto não pausar |
| Autenticação | Própria, no Spring Security: BCrypt, access JWT de 15 min validado sem banco, refresh token opaco com hash no banco, rotação a cada uso, revogável por dispositivo |
| E-mails | Brevo gratuito (300/dia) para verificação, recuperação de senha e convites |
| Web | React + TypeScript (Vite) no Cloudflare Pages, deploy pelo GitHub Actions |
| Mobile | Flutter, APK Android gerado no GitHub Actions |
| Lembretes | Notificações locais no Flutter (`flutter_local_notifications`). Avisos entre o casal por FCM ([ADR 0053](adr/0053-avisos-do-casal-por-fcm.md)) e de limite por categoria ([ADR 0055](adr/0055-limite-mensal-por-categoria.md)) |
| Importação do banco | Android lê notificações de compra do Itaú e do Nubank (e Pix recebido, que vira rascunho de receita) (serviço nativo próprio) e cria rascunhos para revisar (aparecem no sino do topo, junto com as parcelas que vencem hoje); tudo local. Ver [ADR 0043](adr/0043-importar-despesas-das-notificacoes.md) |
| IA (MCP) | Servidor MCP em `/mcp` na própria API, com login OAuth reaproveitando as sessões, para lançar e consultar despesas pelo Claude e outras IAs. Ver [ADR 0047](adr/0047-servidor-mcp-e-login-oauth.md) e [mcp.md](mcp.md) |
| Contratos | OpenAPI gerado pela API em `packages/api-contracts`, de onde saem os clientes Dart e TypeScript |
| Segredos | Só em GitHub Secrets; valores não sensíveis em GitHub Variables. Google Cloud via Workload Identity Federation |

## Fases

1. Fundação (monorepo, apps, pipelines, contratos, design system)
2. Gestão financeira básica (cadastro/auth, despesas, categorias, parcelas, resumo mensal)
3. Planejamento (receitas, orçamento, 50/30/20, indicadores, histórico)
4. Recursos adicionais (lembretes, conta compartilhada, convites, permissões, auditoria)
5. Finalização (testes integrados, validação de cálculos, deploys)

## Identidade visual

Identidade 2.0 (ADR 0027), com tokens espelhados em `apps/web/src/index.css` e
`apps/mobile/lib/app/theme/spendly_colors.dart`. Roxo principal `#7058C8`, lilás `#A99AE8`,
azul `#5487CC`, texto `#20243A`, lavanda `#E9E5F8`, fundo `#F5F6FA`. Títulos em Sora, interface
em Inter. O logo é o S em fita com degradê roxo, azul e turquesa; o degradê fica só no logo.
