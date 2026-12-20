
# SharedAccount


## Properties

Name | Type
------------ | -------------
`createdAt` | Date
`id` | string
`members` | [Array&lt;SharedAccountMember&gt;](SharedAccountMember.md)
`name` | string

## Example

```typescript
import type { SharedAccount } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "createdAt": null,
  "id": null,
  "members": null,
  "name": null,
} satisfies SharedAccount

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as SharedAccount
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


