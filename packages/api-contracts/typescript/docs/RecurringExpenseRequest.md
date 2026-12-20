
# RecurringExpenseRequest


## Properties

Name | Type
------------ | -------------
`amountCents` | number
`categoryId` | string
`dayOfMonth` | number
`description` | string

## Example

```typescript
import type { RecurringExpenseRequest } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": 150000,
  "categoryId": null,
  "dayOfMonth": 5,
  "description": null,
} satisfies RecurringExpenseRequest

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as RecurringExpenseRequest
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


