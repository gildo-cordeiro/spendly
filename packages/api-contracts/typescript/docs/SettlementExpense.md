
# SettlementExpense

Despesa do casal com a parcela que vence no mês

## Properties

Name | Type
------------ | -------------
`amountCents` | number
`categoryName` | string
`date` | Date
`description` | string
`expenseId` | string
`paidBy` | [SettlementPerson](SettlementPerson.md)

## Example

```typescript
import type { SettlementExpense } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": null,
  "categoryName": null,
  "date": null,
  "description": null,
  "expenseId": null,
  "paidBy": null,
} satisfies SettlementExpense

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as SettlementExpense
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


