# 0042. Perfil ativo resolvido em um lugar só

- Status: aceito
- Data: 2026-12-21
- Complementa: [0023](0023-conta-compartilhada-e-registros-pessoais.md)

## Contexto

Cada endpoint por perfil repetia `@RequestParam(defaultValue = "PERSONAL") profile` e `profiles.resolve(jwt.userId, profile)`.
Esquecer o parâmetro num endpoint novo gravaria o registro do casal no perfil pessoal sem aviso (issue #212).

## Decisão

- O controller recebe `@ActiveOwnership owner: Ownership`. Um `HandlerMethodArgumentResolver` lê o usuário do JWT e o
  `profile` da query (padrão `PERSONAL`, valor inválido responde `VALIDATION_FAILED`) e entrega o `Ownership` pelo
  `ProfileResolver`.
- Um `OperationCustomizer` do springdoc acrescenta o query param `profile` a todo endpoint que usa `@ActiveOwnership`,
  então o contrato continua o mesmo (a única diferença é a ordem dos parâmetros de `listGoals`).

## Consequências

- Endpoint novo por perfil só declara `@ActiveOwnership owner: Ownership`; o parâmetro e a documentação vêm de graça.
- `Ownership.profile` devolve o perfil, para respostas que o expõem (humor).
