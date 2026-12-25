
# CategoryComparison


## Properties

Name | Type
------------ | -------------
`biggestDecrease` | [CategoryChange](CategoryChange.md)
`biggestIncrease` | [CategoryChange](CategoryChange.md)
`changeBasisPoints` | number
`differenceCents` | number
`items` | [Array&lt;CategoryChange&gt;](CategoryChange.md)
`month` | string
`previousMonth` | string
`previousTotalCents` | number
`totalCents` | number

## Example

```typescript
import type { CategoryComparison } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "biggestDecrease": null,
  "biggestIncrease": null,
  "changeBasisPoints": null,
  "differenceCents": null,
  "items": null,
  "month": 2026-12,
  "previousMonth": 2026-12,
  "previousTotalCents": null,
  "totalCents": null,
} satisfies CategoryComparison

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as CategoryComparison
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


