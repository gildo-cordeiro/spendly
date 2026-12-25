
# Expense


## Properties

Name | Type
------------ | -------------
`amountCents` | number
`card` | [Card](Card.md)
`category` | [Category](Category.md)
`createdAt` | Date
`date` | Date
`description` | string
`firstInstallmentNumber` | number
`id` | string
`installmentCount` | number
`installments` | [Array&lt;Installment&gt;](Installment.md)
`note` | string
`paidBy` | [ExpenseAuthor](ExpenseAuthor.md)
`paymentMethod` | string
`recurring` | boolean
`recurringUntil` | string
`registeredBy` | [ExpenseAuthor](ExpenseAuthor.md)

## Example

```typescript
import type { Expense } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": null,
  "card": null,
  "category": null,
  "createdAt": null,
  "date": null,
  "description": null,
  "firstInstallmentNumber": null,
  "id": null,
  "installmentCount": null,
  "installments": null,
  "note": null,
  "paidBy": null,
  "paymentMethod": null,
  "recurring": null,
  "recurringUntil": 2027-12,
  "registeredBy": null,
} satisfies Expense

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as Expense
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


