
# MoveExpenseRequest


## Properties

Name | Type
------------ | -------------
`cardId` | string
`categoryId` | string
`targetProfile` | string

## Example

```typescript
import type { MoveExpenseRequest } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "cardId": null,
  "categoryId": null,
  "targetProfile": null,
} satisfies MoveExpenseRequest

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as MoveExpenseRequest
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


