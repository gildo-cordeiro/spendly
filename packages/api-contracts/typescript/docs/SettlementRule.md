
# SettlementRule

Regra de divisão em vigor no mês consultado

## Properties

Name | Type
------------ | -------------
`customBasisPoints` | number
`customUserId` | string
`effectiveFrom` | string
`mode` | string

## Example

```typescript
import type { SettlementRule } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "customBasisPoints": null,
  "customUserId": null,
  "effectiveFrom": 2027-01,
  "mode": null,
} satisfies SettlementRule

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as SettlementRule
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


