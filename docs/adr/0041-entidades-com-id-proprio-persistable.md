# 0041. Entidades com id próprio herdam de UuidEntity

- Status: aceito
- Data: 2026-12-21

## Contexto

As entidades geram o `UUID` no construtor. Sem `@Version` nem `Persistable`, o Spring Data decide que uma entidade com id
preenchido não é nova e `save` vira `merge`, com um `SELECT` antes de cada `INSERT`. Uma compra em 60 parcelas fazia 60
consultas inúteis (issue #211).

## Decisão

- Toda entidade herda de `UuidEntity` (`app.spendly.api.persistence`), que guarda o `@Id`, implementa `Persistable<UUID>`
  e marca a entidade como persistida em `@PostPersist` e `@PostLoad`. Uma entidade recém-criada é nova e vai direto para
  `persist`.
- O atributo continua se chamando `id`, então as consultas JPQL não mudam. Sem migração e sem mudança no contrato.

## Consequências

- Entidade nova segue o padrão: `class X(...) : UuidEntity()`, sem declarar o próprio `@Id`.
- `ExpenseTest` mede os comandos SQL de uma compra em 12 parcelas contra uma à vista e exige um `INSERT` por parcela.
