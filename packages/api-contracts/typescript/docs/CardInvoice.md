
# CardInvoice


## Properties

Name | Type
------------ | -------------
`cardId` | string
`installmentCount` | number
`month` | string

## Example

```typescript
import type { CardInvoice } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "cardId": null,
  "installmentCount": null,
  "month": 2026-12,
} satisfies CardInvoice

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as CardInvoice
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


