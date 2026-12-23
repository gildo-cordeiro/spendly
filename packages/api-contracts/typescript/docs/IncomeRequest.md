
# IncomeRequest


## Properties

Name | Type
------------ | -------------
`amountCents` | number
`categoryId` | string
`date` | Date
`description` | string
`recurring` | boolean
`recurringScope` | string
`recurringUntil` | string
`referenceMonth` | string

## Example

```typescript
import type { IncomeRequest } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": 500000,
  "categoryId": null,
  "date": null,
  "description": null,
  "recurring": null,
  "recurringScope": null,
  "recurringUntil": 2027-12,
  "referenceMonth": 2026-12,
} satisfies IncomeRequest

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as IncomeRequest
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


