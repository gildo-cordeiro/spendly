# 0003. Padronizar versão, erros, dinheiro e datas no contrato da API

- Status: Aceita
- Data: 2026-12-13

## Contexto

Mobile e web consomem a API por clientes gerados do OpenAPI. Antes do primeiro endpoint de
negócio, o contrato precisa de regras estáveis para versão, erros, dinheiro e datas; mudar
isso depois quebraria os dois clientes ao mesmo tempo.

## Decisão

- **Versão no caminho.** Todo `@RestController` em `app.spendly.api` recebe o prefixo `/v1`
  automaticamente (`ApiVersionConfig`). Os controllers declaram só o recurso
  (`@RequestMapping("/expenses")`). `/health` e a documentação ficam fora do prefixo. Mudança
  incompatível cria `/v2` para os recursos afetados.
- **Erros em Problem Details (RFC 9457)**, `Content-Type: application/problem+json`, gerados pelo
  `ApiExceptionHandler`, inclusive 401 e 403 do Spring Security. Campos:
  - `code`: código estável (enum `ErrorCode`), que é o que os clientes usam para decidir;
  - `type`: `urn:spendly:problem:<code-em-kebab>`;
  - `title` e `detail`: textos em pt-BR para exibição;
  - `status`;
  - `errors`: lista `{field, message}` quando `code` é `VALIDATION_FAILED`.
  Erros inesperados viram `INTERNAL_ERROR` sem detalhe interno (o stack trace só vai para o log).
  Regras de negócio lançam `ApiException` com um `ErrorCode`; código novo entra no enum.
  Mensagens de validação ficam sempre em pt-BR (locale fixo `pt_BR`).
- **Dinheiro em centavos inteiros** (`integer`, `int64`) em BRL, com sufixo `Cents` no nome do
  campo (`amountCents`, `totalCents`). Nunca ponto flutuante. No backend o cálculo usa
  `BigDecimal` com escala 2 ou `long` de centavos, convertido na borda.
- **Datas em ISO 8601:** data como `YYYY-MM-DD` (`LocalDate`), mês de referência como `YYYY-MM`
  (`YearMonth`, documentado como string com padrão no OpenAPI) e instantes em UTC com `Z`
  (`2026-12-13T17:00:00Z`). O mês de uma data é calculado na API no fuso do usuário (padrão
  `America/Fortaleza`), não no cliente.

## Alternativas consideradas

- Versionamento nativo do Spring Framework 7 (header ou segmento `{version}`): mais flexível,
  mas exige o segmento em cada mapeamento e complica os clientes gerados; o prefixo fixo basta.
- Dinheiro como decimal em string (`"1234.56"`): exato, mas obriga parse nos clientes e
  convive mal com validação numérica; centavos inteiros cabem com folga no `number` do JS.
- Formato de erro próprio: o Problem Details já é padrão, suportado pelo Spring e conhecido
  pelos clientes HTTP.

## Consequências

- Clientes tratam erros pelo `code`, sem depender do texto.
- A formatação de moeda (R$ 1.234,56) é só de exibição, nos clientes.
- Endpoints fora de `app.spendly.api` ou que não sejam `@RestController` não ganham o prefixo;
  revisar se surgir esse caso.
