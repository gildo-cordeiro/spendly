
# PlanRequest


## Properties

Name | Type
------------ | -------------
`incomeCents` | number
`needsBasisPoints` | number
`savingsBasisPoints` | number
`wantsBasisPoints` | number

## Example

```typescript
import type { PlanRequest } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "incomeCents": 500000,
  "needsBasisPoints": 5000,
  "savingsBasisPoints": 2000,
  "wantsBasisPoints": 3000,
} satisfies PlanRequest

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as PlanRequest
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


