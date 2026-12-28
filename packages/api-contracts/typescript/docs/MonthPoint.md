
# MonthPoint


## Properties

Name | Type
------------ | -------------
`balanceCents` | number
`expensesCents` | number
`goalTransfersCents` | number
`incomeCents` | number
`month` | string
`paidCents` | number

## Example

```typescript
import type { MonthPoint } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "balanceCents": null,
  "expensesCents": null,
  "goalTransfersCents": null,
  "incomeCents": null,
  "month": 2026-12,
  "paidCents": null,
} satisfies MonthPoint

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as MonthPoint
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


