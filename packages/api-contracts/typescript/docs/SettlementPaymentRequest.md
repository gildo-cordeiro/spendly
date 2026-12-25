
# SettlementPaymentRequest


## Properties

Name | Type
------------ | -------------
`amountCents` | number
`month` | string
`note` | string
`payerId` | string
`settledOn` | Date

## Example

```typescript
import type { SettlementPaymentRequest } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": null,
  "month": 2026-12,
  "note": null,
  "payerId": null,
  "settledOn": null,
} satisfies SettlementPaymentRequest

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as SettlementPaymentRequest
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


