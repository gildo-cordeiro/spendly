
# BudgetGroupShare


## Properties

Name | Type
------------ | -------------
`budgetGroup` | string
`shareBasisPoints` | number
`totalCents` | number

## Example

```typescript
import type { BudgetGroupShare } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "budgetGroup": null,
  "shareBasisPoints": null,
  "totalCents": null,
} satisfies BudgetGroupShare

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as BudgetGroupShare
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


