<!--
Branch no padrão <tipo>/<nº da issue>-<titulo-curto>, ex.: feat/12-cadastro-despesa.
Tipos: feat, fix, chore, docs, refactor, test, ci, build, perf, style, revert.
O workflow "pr-checks" falha se o nome da branch não seguir o padrão.
-->

## Issue relacionada

Closes #

## Resumo

<!-- O que muda e por quê, em 1 a 3 frases. -->

## Apps afetados

- [ ] `apps/mobile`
- [ ] `apps/web`
- [ ] `backend/api`
- [ ] `packages/api-contracts`
- [ ] Docs / infraestrutura (`docs/`, `.github/`, `.claude/`)

## Como testar

<!-- Passos ou comandos para validar a mudança. -->

## Checklist

- [ ] Branch no padrão `<tipo>/<nº da issue>-<titulo-curto>`
- [ ] Testes adicionados ou atualizados, e rodando verde
- [ ] Contrato OpenAPI: endpoint novo ou alterado tem `openapi.yaml` atualizado por `./mvnw verify` e clientes regenerados no mesmo PR (ou não se aplica)
- [ ] Decisão de arquitetura nova tem ADR em `docs/adr/` (ou não se aplica)
- [ ] Agente de revisão do app rodado (`mobile-reviewer`, `web-reviewer`, `api-reviewer`), um por app tocado
- [ ] Regras financeiras ficam só na API; mobile e web não calculam totais, 50/30/20, parcelas ou saldos
- [ ] Schema só por migração Flyway nova (nunca editar uma já aplicada)
- [ ] Nenhum segredo no código; pasta nova coberta pelos `paths` do workflow certo
