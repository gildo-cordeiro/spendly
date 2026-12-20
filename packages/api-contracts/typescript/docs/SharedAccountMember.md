
# SharedAccountMember


## Properties

Name | Type
------------ | -------------
`joinedAt` | Date
`name` | string
`role` | string
`userId` | string

## Example

```typescript
import type { SharedAccountMember } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "joinedAt": null,
  "name": null,
  "role": null,
  "userId": null,
} satisfies SharedAccountMember

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as SharedAccountMember
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


