
# ForecastItem


## Properties

Name | Type
------------ | -------------
`amountCents` | number
`category` | [Category](Category.md)
`description` | string
`dueDate` | Date
`expenseId` | string
`fixed` | boolean

## Example

```typescript
import type { ForecastItem } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": null,
  "category": null,
  "description": null,
  "dueDate": null,
  "expenseId": null,
  "fixed": null,
} satisfies ForecastItem

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as ForecastItem
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


