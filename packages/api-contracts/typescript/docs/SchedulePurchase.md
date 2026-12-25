
# SchedulePurchase


## Properties

Name | Type
------------ | -------------
`cardId` | string
`category` | [Category](Category.md)
`description` | string
`expenseId` | string
`installmentCents` | number
`installmentCount` | number
`lastDueDate` | Date
`nextDueDate` | Date
`nextNumber` | number
`paidCount` | number
`remainingCents` | number

## Example

```typescript
import type { SchedulePurchase } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "cardId": null,
  "category": null,
  "description": null,
  "expenseId": null,
  "installmentCents": null,
  "installmentCount": null,
  "lastDueDate": null,
  "nextDueDate": null,
  "nextNumber": null,
  "paidCount": null,
  "remainingCents": null,
} satisfies SchedulePurchase

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as SchedulePurchase
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


