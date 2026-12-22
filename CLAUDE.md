# CLAUDE.md

Guia para agentes de IA (e pessoas) que trabalham neste repositório.

## Projeto

Spendly: finanças pessoais e de casal. Monorepo com três apps independentes que
compartilham uma API. Visão geral em [docs/architecture.md](docs/architecture.md).

| Pasta | Stack | Comandos principais |
|---|---|---|
| `apps/mobile` | Flutter (Android) | `flutter pub get`, `flutter analyze`, `flutter test`, `flutter build apk` |
| `apps/web` | React + TS (Vite) | `npm ci`, `npm run lint`, `npm run typecheck`, `npm test`, `npm run build` |
| `apps/api` | Spring Boot, Kotlin (JVM 21), Gradle (Kotlin DSL) | `./gradlew build` (precisa de Docker), `./gradlew bootRun` |
| `packages/api-contracts` | OpenAPI + clientes gerados | `./generate.sh` |

Detalhes em [docs/development.md](docs/development.md) e [docs/deploy.md](docs/deploy.md).

## Regras do projeto

1. **Não implemente features sem autorização explícita do Gildo.** Proponha, espere o ok.
2. **Orçamento zero.** Só serviços com plano gratuito. Não adicione dependência de serviço pago.
3. **Regras financeiras só na API.** Mobile e web exibem e validam formato; não calculam
   totais, 50/30/20, parcelas ou saldos.
4. **Contrato primeiro.** Endpoint novo ou alterado: rode `./gradlew build` em `apps/api` (regrava
   `packages/api-contracts/openapi.yaml`), regenere os clientes e faça commit junto.
   Nunca edite `openapi.yaml` ou clientes gerados à mão.
5. **Schema só por Flyway.** Nova migração `V<n>__descricao.sql`; nunca edite uma já
   aplicada. Hibernate fica em `ddl-auto: validate`.
6. **Nenhum segredo no repositório** (ele é público). Use variáveis de ambiente e GitHub Secrets.
7. **Dinheiro nunca em ponto flutuante.** `BigDecimal`/centavos no backend; centavos ou o
   tipo do contrato nos clientes.
8. **Erros num lugar só.** Na API, todo erro passa pelo `GlobalExceptionHandler`
   (`@RestControllerAdvice`) e sai como `ProblemDetail`; controllers só lançam `ApiException`.
9. **Decisão de arquitetura nova vira ADR** em [docs/adr/](docs/adr/README.md), no mesmo PR.
   Os ADRs nascem ao longo do projeto, quando a decisão é implementada.
10. **Deploys independentes.** Cada app tem seu workflow com filtro de paths. Ao criar
   pastas novas, ajuste os `paths` do workflow certo.

## Regras de negócio que não podem quebrar

- Toda despesa tem um responsável pelo registro.
- Despesa compartilhada conta **uma única vez** no orçamento conjunto.
- Despesas pessoais e compartilhadas não se confundem.
- Parcelas distribuídas nos meses corretos, com a soma igual ao total.
- Categorias têm classificação 50/30/20.
- Histórico financeiro é preservado; permissões da conta compartilhada são checadas no backend.

## Convenções

- Idioma: código e identificadores em inglês; documentação, mensagens de commit e textos
  da interface em português (pt-BR).
- Commits pequenos e descritivos; um PR por assunto, citando os apps afetados.

## Branches e PRs

Todo trabalho parte de uma issue e de uma branch criada a partir de `main` no padrão:

```
<tipo>/<nº da issue>-<titulo-curto>
```

- Tipos: `feat`, `fix`, `chore`, `docs`, `refactor`, `test`, `ci`, `build`, `perf`, `style`, `revert`.
- Título curto em minúsculas, sem acento, palavras separadas por hífen.
- Exemplos: `feat/12-cadastro-despesa`, `fix/31-parcela-virada-de-ano`, `docs/01-teste`.
- Sem issue? Crie uma antes (é ela que dá o número). Só branches do Dependabot ficam de fora.
- Agentes de IA seguem o mesmo padrão, mesmo que o ambiente sugira outro nome de branch
  (como `claude/...`): crie a branch no padrão e faça push nela.

O workflow `pr-checks` (`.github/workflows/pr-checks.yml`) falha o PR quando o nome da branch
não segue o padrão. O PR usa o template `.github/pull_request_template.md`: preencha
`Closes #<nº>`, resumo, apps afetados, como testar e o checklist (contrato OpenAPI, ADR,
testes e agente de revisão do app).
- Web: tudo que se adiciona ou edita (meta, aporte, categoria, cartão, despesa, receita, convite)
  abre em modal com `DetailsModal` e a linha de ações `form-actions`; não crie formulário inline.
- Cores da marca: use os tokens (`apps/web/src/index.css`,
  `apps/mobile/lib/app/theme/spendly_colors.dart`), nunca hex solto.
- Flutter: importe `package:material_ui/material_ui.dart`.
- **Comentários no código só quando necessários.** O código deve se explicar por nomes
  claros. Comente apenas o "porquê" não óbvio (regra de negócio, workaround, limitação
  externa). Não escreva comentários que repetem o que o código faz, narram a mudança
  ("adicionado", "corrigido", "novo") ou marcam seções óbvias. Documentação de API pública
  (Javadoc, `///`, TSDoc) só onde agrega.

## Skills

Em `.claude/skills/` há uma skill por app com o "como implementar" (stack, estrutura,
comandos): `spendly-api`, `spendly-mobile` e `spendly-web`. Elas seguem este arquivo; em
caso de conflito, vale o `CLAUDE.md`.

## Revisão

Há um agente de revisão por app em `.claude/agents/`. Use o que corresponde ao que mudou
antes de abrir ou atualizar um PR:

| Agente | Quando usar |
|---|---|
| `mobile-reviewer` | Mudanças em `apps/mobile` |
| `web-reviewer` | Mudanças em `apps/web` |
| `api-reviewer` | Mudanças em `apps/api` ou `packages/api-contracts` |

Se o PR tocar mais de um app, rode um agente para cada.
