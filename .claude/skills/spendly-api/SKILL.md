---
name: spendly-api
description: Implementa e mantém a API do Spendly em backend/api (Spring Boot, Java 21, Maven, Flyway, Postgres no Supabase, Cloud Run). Use ao criar ou mudar endpoints, entidades, migrações, autenticação, despesas, parcelas, categorias, receitas, orçamento 50/30/20, conta compartilhada, convites, auditoria, e-mails ou o deploy da API.
---

# Spendly — API (backend/api)

Leia o `CLAUDE.md` da raiz antes de começar: ele prevalece sobre esta skill. Visão geral e
decisões em `docs/architecture.md`; comandos em `docs/development.md`; deploy em `docs/deploy.md`.

## Antes de escrever código

1. Feature nova só com o ok explícito do Gildo. Proponha um plano curto e espere.
2. Orçamento zero: nenhum serviço ou dependência paga (nada de Cloud SQL, Secret Manager pago,
   instâncias mínimas no Cloud Run etc.).
3. Decisão de arquitetura nova (formato canônico de dinheiro, estratégia de auditoria, FCM...)
   vira ADR em `docs/adr/` no mesmo PR.

## Stack em uso

- Spring Boot, Java 21, Maven (`./mvnw`), pacote base `app.spendly.api`.
- Spring Data JPA + Postgres (Supabase gratuito, só como banco). Hibernate em `ddl-auto: validate`,
  `open-in-view` desligado, pool pequeno (limite de conexões do plano gratuito).
- Flyway: migração nova `src/main/resources/db/migration/V<n>__descricao.sql`. Nunca edite uma
  migração já aplicada; não há undo, então escreva migrações seguras para dados existentes.
- springdoc gera o OpenAPI. Testes com JUnit 5 + Testcontainers (Docker).
- Cloud Run escala a zero: nada de estado ou agendamento em memória; cuide do tempo de startup.
- `GET /health` consulta o banco; o workflow `supabase-keepalive.yml` depende disso para o
  Supabase não pausar. Não remova a consulta.

## Organização

Separe transporte (controllers, DTOs como `record`, Bean Validation, mapeamento de erros),
aplicação (casos de uso, transações), domínio (entidades, invariantes, regras de dinheiro) e
infraestrutura (repositórios, Brevo). Regras financeiras nunca ficam em controller.
Siga a organização que já existir no código antes de criar uma nova.

## Contrato primeiro

- Endpoints versionados em `/v1/...`; DTOs separados das entidades JPA.
- `./mvnw verify` regrava `packages/api-contracts/openapi.yaml`. Depois rode
  `packages/api-contracts/generate.sh` e faça commit de tudo junto. Nunca edite `openapi.yaml`
  nem os clientes gerados à mão.
- Mudança incompatível no contrato: sinalize no PR e coordene com mobile e web.
- Erros num formato único (ex.: Problem Details do Spring), sem stack trace nem detalhes internos.

## Autenticação (decidida, não reinvente)

- Própria, no Spring Security. Senha com BCrypt; nunca logada nem devolvida.
- Access JWT de 15 min, validado sem banco.
- Refresh token opaco, salvo só como hash, rotacionado a cada uso, revogável por dispositivo;
  reuso de um refresh já rotacionado revoga a família inteira.
- Tudo protegido por padrão; públicos só `/health`, docs e os endpoints de auth.
- E-mails (verificação, recuperação de senha, convites) pelo Brevo gratuito (300/dia): trate o
  limite e falhas sem quebrar o fluxo principal; chave só por variável de ambiente.

## Regras financeiras (só aqui são calculadas)

- Dinheiro nunca em `double`/`float`: `BigDecimal` com escala 2 e `RoundingMode` explícito, ou
  centavos `long`. Use um único formato no contrato (se ainda não decidido, proponha um ADR).
- Parcelas: valor total da compra separado do valor da parcela; uma parcela por mês de
  vencimento; soma das parcelas igual ao total, com o resto de centavos tratado de forma
  determinística. Compra e parcelas gravadas na mesma transação; criação idempotente.
- Resumo mensal soma a parcela que vence no mês, não o total da compra.
- 50/30/20: percentuais configuráveis (padrão 50/30/20, soma 100%), base de renda explícita.
  Categorias classificadas como necessidades, desejos ou poupança/investimentos, ou sem
  classificação. Devolva planejado, realizado, restante e utilização.
- Categorias referenciadas por despesas são arquivadas, não apagadas.
- Datas financeiras como `LocalDate`; mês calculado no fuso configurado (padrão
  `America/Fortaleza`). Teste virada de ano, fim de mês e anos bissextos.

## Conta compartilhada e permissões

- Despesa tem escopo explícito (pessoal ou compartilhada) e sempre um responsável pelo registro.
- Despesa compartilhada conta uma única vez no total do casal; pessoal não aparece para o outro.
- Checar participação e permissão em toda leitura e escrita, no caso de uso; nunca confiar em um
  ID de conta enviado pelo cliente (IDOR). Remoção de integrante corta o acesso na hora.
- No máximo dois integrantes ativos. Convite com token aleatório, com validade, uso único,
  guardado como hash, aceite explícito.
- Alterações em dados compartilhados geram registro de auditoria (quem, quando, valor anterior).
  Histórico financeiro não é apagado.

## Lembretes

Lembretes de registro são notificações locais no app Flutter; a API não agenda nem envia push.
No máximo guarda preferências se o produto pedir. Avisos entre o casal via FCM são fase futura
e começam por um ADR.

## Segredos e logs

Nada de segredo no código ou no `application.yml` (o repositório é público): variáveis de
ambiente, vindas de GitHub Secrets no deploy. Tokens, senhas e dados financeiros fora dos logs.

## Testes

Testes de integração com Testcontainers para cada regra nova, incluindo:
parcelas na virada de mês/ano e resto de centavos, 50/30/20 com percentuais customizados,
isolamento pessoal/compartilhado e soma única, acesso de um usuário a dados de outra conta
(deve falhar), rotação e reuso de refresh token, convite expirado/reusado, migrações sobre dados
existentes.

## Fechando a tarefa

1. Trabalhe numa branch `<tipo>/<nº da issue>-<titulo-curto>` (ex.: `feat/12-cadastro-despesa`)
   e abra o PR com o template preenchido. Detalhes em `CLAUDE.md`, seção "Branches e PRs".
2. `./mvnw verify` em `backend/api` (precisa de Docker). Informe o resultado real; se não rodou,
   diga que não rodou.
3. Se o contrato mudou: `openapi.yaml` e clientes regenerados no mesmo commit.
4. Pasta nova fora de `backend/api`? Ajuste os `paths` do workflow certo.
5. Rode o agente `api-reviewer` antes de abrir ou atualizar o PR.
6. Resuma arquivos alterados, mudanças de contrato e schema, e riscos.
