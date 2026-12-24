
# CategoryLimit


## Properties

Name | Type
------------ | -------------
`limitCents` | number
`remainingCents` | number
`status` | string
`usedBasisPoints` | number

## Example

```typescript
import type { CategoryLimit } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "limitCents": null,
  "remainingCents": null,
  "status": null,
  "usedBasisPoints": null,
} satisfies CategoryLimit

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as CategoryLimit
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


