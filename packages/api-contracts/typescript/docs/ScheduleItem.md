
# ScheduleItem


## Properties

Name | Type
------------ | -------------
`amountCents` | number
`cardId` | string
`category` | [Category](Category.md)
`description` | string
`dueDate` | Date
`expenseId` | string
`installmentCount` | number
`last` | boolean
`number` | number
`paid` | boolean

## Example

```typescript
import type { ScheduleItem } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": null,
  "cardId": null,
  "category": null,
  "description": null,
  "dueDate": null,
  "expenseId": null,
  "installmentCount": null,
  "last": null,
  "number": null,
  "paid": null,
} satisfies ScheduleItem

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as ScheduleItem
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


