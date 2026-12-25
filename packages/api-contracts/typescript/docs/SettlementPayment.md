
# SettlementPayment


## Properties

Name | Type
------------ | -------------
`amountCents` | number
`id` | string
`month` | string
`note` | string
`payer` | [SettlementPerson](SettlementPerson.md)
`receiver` | [SettlementPerson](SettlementPerson.md)
`settledOn` | Date

## Example

```typescript
import type { SettlementPayment } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": null,
  "id": null,
  "month": 2026-12,
  "note": null,
  "payer": null,
  "receiver": null,
  "settledOn": null,
} satisfies SettlementPayment

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as SettlementPayment
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


