
# RegistrantShare


## Properties

Name | Type
------------ | -------------
`name` | string
`shareBasisPoints` | number
`totalCents` | number
`userId` | string

## Example

```typescript
import type { RegistrantShare } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "name": null,
  "shareBasisPoints": null,
  "totalCents": null,
  "userId": null,
} satisfies RegistrantShare

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as RegistrantShare
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


