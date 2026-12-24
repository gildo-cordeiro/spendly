
# CategorySpending


## Properties

Name | Type
------------ | -------------
`category` | [Category](Category.md)
`limit` | [CategoryLimit](CategoryLimit.md)
`totalCents` | number

## Example

```typescript
import type { CategorySpending } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "category": null,
  "limit": null,
  "totalCents": null,
} satisfies CategorySpending

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as CategorySpending
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


