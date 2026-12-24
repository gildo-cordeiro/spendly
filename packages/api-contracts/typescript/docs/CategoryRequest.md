
# CategoryRequest


## Properties

Name | Type
------------ | -------------
`budgetGroup` | string
`color` | string
`icon` | string
`kind` | string
`monthlyLimitCents` | number
`name` | string

## Example

```typescript
import type { CategoryRequest } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "budgetGroup": null,
  "color": #5275D8,
  "icon": home,
  "kind": null,
  "monthlyLimitCents": null,
  "name": null,
} satisfies CategoryRequest

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as CategoryRequest
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


