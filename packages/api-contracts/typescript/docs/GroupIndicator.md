
# GroupIndicator


## Properties

Name | Type
------------ | -------------
`basisPoints` | number
`budgetGroup` | string
`plannedCents` | number
`remainingCents` | number
`status` | string
`usedBasisPoints` | number
`usedCents` | number

## Example

```typescript
import type { GroupIndicator } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "basisPoints": null,
  "budgetGroup": null,
  "plannedCents": null,
  "remainingCents": null,
  "status": null,
  "usedBasisPoints": null,
  "usedCents": null,
} satisfies GroupIndicator

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as GroupIndicator
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


