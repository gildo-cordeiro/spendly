
# CardRequest


## Properties

Name | Type
------------ | -------------
`brand` | string
`closingDay` | number
`color` | string
`dueDay` | number
`lastDigits` | string
`name` | string

## Example

```typescript
import type { CardRequest } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "brand": null,
  "closingDay": 25,
  "color": #5275D8,
  "dueDay": 5,
  "lastDigits": 1234,
  "name": null,
} satisfies CardRequest

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as CardRequest
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


