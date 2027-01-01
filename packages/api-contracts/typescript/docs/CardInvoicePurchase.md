
# CardInvoicePurchase


## Properties

Name | Type
------------ | -------------
`amountCents` | number
`date` | Date
`description` | string
`expenseId` | string
`installmentCount` | number
`installmentNumber` | number
`paid` | boolean
`registeredAt` | Date

## Example

```typescript
import type { CardInvoicePurchase } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": null,
  "date": null,
  "description": null,
  "expenseId": null,
  "installmentCount": null,
  "installmentNumber": null,
  "paid": null,
  "registeredAt": null,
} satisfies CardInvoicePurchase

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as CardInvoicePurchase
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


