
# Income


## Properties

Name | Type
------------ | -------------
`amountCents` | number
`categoryId` | string
`createdAt` | Date
`date` | Date
`description` | string
`id` | string
`recurring` | boolean
`recurringUntil` | string
`referenceMonth` | string

## Example

```typescript
import type { Income } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": null,
  "categoryId": null,
  "createdAt": null,
  "date": null,
  "description": null,
  "id": null,
  "recurring": null,
  "recurringUntil": 2027-12,
  "referenceMonth": 2026-12,
} satisfies Income

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as Income
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


