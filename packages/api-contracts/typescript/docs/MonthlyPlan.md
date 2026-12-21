
# MonthlyPlan


## Properties

Name | Type
------------ | -------------
`groups` | [Array&lt;GroupIndicator&gt;](GroupIndicator.md)
`incomeCents` | number
`month` | string
`spendingCeilingCents` | number
`unclassifiedCents` | number

## Example

```typescript
import type { MonthlyPlan } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "groups": null,
  "incomeCents": null,
  "month": 2026-12,
  "spendingCeilingCents": null,
  "unclassifiedCents": null,
} satisfies MonthlyPlan

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as MonthlyPlan
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


