
# CardInvoiceDetail


## Properties

Name | Type
------------ | -------------
`amountCents` | number
`cardId` | string
`closingDate` | Date
`dueDate` | Date
`month` | string
`purchases` | [Array&lt;CardInvoicePurchase&gt;](CardInvoicePurchase.md)
`status` | string

## Example

```typescript
import type { CardInvoiceDetail } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": null,
  "cardId": null,
  "closingDate": null,
  "dueDate": null,
  "month": 2026-12,
  "purchases": null,
  "status": null,
} satisfies CardInvoiceDetail

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as CardInvoiceDetail
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


