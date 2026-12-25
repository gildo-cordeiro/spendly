
# SettlementMember


## Properties

Name | Type
------------ | -------------
`balanceCents` | number
`paidCents` | number
`person` | [SettlementPerson](SettlementPerson.md)
`settledCents` | number
`shareBasisPoints` | number
`shareCents` | number

## Example

```typescript
import type { SettlementMember } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "balanceCents": null,
  "paidCents": null,
  "person": null,
  "settledCents": null,
  "shareBasisPoints": null,
  "shareCents": null,
} satisfies SettlementMember

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as SettlementMember
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


