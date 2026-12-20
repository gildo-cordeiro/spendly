
# SharedAccountInvitation


## Properties

Name | Type
------------ | -------------
`createdAt` | Date
`email` | string
`expiresAt` | Date
`id` | string
`status` | string

## Example

```typescript
import type { SharedAccountInvitation } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "createdAt": null,
  "email": null,
  "expiresAt": null,
  "id": null,
  "status": null,
} satisfies SharedAccountInvitation

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as SharedAccountInvitation
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


