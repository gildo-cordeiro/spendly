
# BudgetStatus

Teto de gastos do mês: necessidades mais desejos do planejamento 50/30/20

## Properties

Name | Type
------------ | -------------
`amountCents` | number
`balanceCents` | number
`usedBasisPoints` | number

## Example

```typescript
import type { BudgetStatus } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": null,
  "balanceCents": null,
  "usedBasisPoints": null,
} satisfies BudgetStatus

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as BudgetStatus
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


