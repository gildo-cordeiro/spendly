# 0010. Escrever a API em Kotlin, com Gradle, dentro de apps/

- Status: Aceita
- Data: 2026-12-13

## Contexto

A API nasceu em Java 21 com Maven, em `backend/api`. O Gildo prefere Kotlin no backend e a
API ainda é pequena (health, convenções de erro, cadastro, verificação de e-mail e login), então
a troca custa pouco agora e fica mais cara a cada funcionalidade nova. A pasta `backend/`
também destoava do resto do monorepo, em que cada app fica em `apps/`.

## Decisão

- Reescrever a API inteira em Kotlin de uma vez, no mesmo PR, mantendo Spring Boot, JVM 21,
  Flyway, Spring Security (JWT HS256 + refresh opaco), springdoc e Testcontainers.
- Trocar Maven por Gradle com Kotlin DSL e Gradle Wrapper.
- Mover a API de `backend/api` para `apps/api`, e o workflow de `backend.yml` para `api.yml`.
  A árvore do [ADR 0002](0002-monorepo-com-deploys-independentes.md) passa a valer com essa pasta.
- Comportamento e contrato idênticos: o `openapi.yaml` não muda. Para isso, campos de request
  são anuláveis no Kotlin (campo ausente vira `VALIDATION_FAILED`, não erro de leitura) e o
  `KotlinNullablePropertyCustomizer` do springdoc fica desligado, para o contrato continuar
  descrevendo os campos pelas anotações de validação.

## Alternativas consideradas

- Migrar aos poucos, com Java e Kotlin convivendo: deixaria dois estilos no código por muito
  tempo para ganhar pouco, já que a base é pequena.
- Manter o Maven com o plugin do Kotlin: funciona, mas o Gradle com Kotlin DSL deixa o build na
  mesma linguagem do código e foi a escolha do Gildo.

## Consequências

- O CI usa `gradle/actions/setup-gradle` para o cache e repete o download de dependências e o
  build da imagem com espera, por causa dos 429 do Maven Central. O Gradle também tenta de novo
  por conta própria (`gradle.properties`).
- Plugins `kotlin-spring` e `kotlin-jpa` são obrigatórios: sem eles os proxies do Spring e as
  entidades do Hibernate quebram.
- Anotações de validação em propriedades de construtor precisam do alvo `@field:`.
- Colunas das entidades são `var` com `protected set`, não `val`: o Hibernate preenche por
  reflexão e campos `final` deixam de aceitar isso nos JDKs futuros (JEP 500).
- Única diferença de comportamento conhecida: o `trim()` do Kotlin também remove espaços não
  separáveis (NBSP) de nome e e-mail, o que o `strip()` do Java não fazia.
- Skill `spendly-api` e agente `api-reviewer` passam a cobrar Kotlin idiomático.
- O handler de erros do [ADR 0003](0003-convencoes-do-contrato-da-api.md) passa a se chamar
  `GlobalExceptionHandler` e continua sendo o único lugar que responde erros, sempre como
  `ProblemDetail`.
