
# Card


## Properties

Name | Type
------------ | -------------
`archived` | boolean
`brand` | string
`closingDay` | number
`color` | string
`dueDay` | number
`id` | string
`lastDigits` | string
`name` | string

## Example

```typescript
import type { Card } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "archived": null,
  "brand": null,
  "closingDay": null,
  "color": #5275D8,
  "dueDay": null,
  "id": null,
  "lastDigits": null,
  "name": null,
} satisfies Card

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as Card
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


