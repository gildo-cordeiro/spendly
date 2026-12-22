
# CardInvoiceSummary


## Properties

Name | Type
------------ | -------------
`amountCents` | number
`cardId` | string
`dueDate` | Date
`month` | string
`paid` | boolean

## Example

```typescript
import type { CardInvoiceSummary } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": null,
  "cardId": null,
  "dueDate": null,
  "month": 2026-12,
  "paid": null,
} satisfies CardInvoiceSummary

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as CardInvoiceSummary
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


