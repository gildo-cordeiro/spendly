
# Spendable

Saldo da conta menos o que vence até o dia antes do próximo salário que ainda não caiu e menos o que falta guardar no mês pelo plano de poupança

## Properties

Name | Type
------------ | -------------
`accountBalanceCents` | number
`payableCents` | number
`payables` | [Array&lt;Payable&gt;](Payable.md)
`pendingReceipts` | [Array&lt;PendingIncome&gt;](PendingIncome.md)
`savingsMissingCents` | number
`spendableCents` | number
`until` | Date

## Example

```typescript
import type { Spendable } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "accountBalanceCents": null,
  "payableCents": null,
  "payables": null,
  "pendingReceipts": null,
  "savingsMissingCents": null,
  "spendableCents": null,
  "until": null,
} satisfies Spendable

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as Spendable
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


