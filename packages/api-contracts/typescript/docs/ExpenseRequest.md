
# ExpenseRequest


## Properties

Name | Type
------------ | -------------
`amountCents` | number
`categoryId` | string
`date` | Date
`description` | string
`installmentCount` | number
`paymentMethod` | string
`recurring` | boolean

## Example

```typescript
import type { ExpenseRequest } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": 12990,
  "categoryId": null,
  "date": null,
  "description": null,
  "installmentCount": 1,
  "paymentMethod": null,
  "recurring": null,
} satisfies ExpenseRequest

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as ExpenseRequest
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


