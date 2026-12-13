
# Session


## Properties

Name | Type
------------ | -------------
`createdAt` | Date
`current` | boolean
`deviceName` | string
`id` | string
`lastUsedAt` | Date

## Example

```typescript
import type { Session } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "createdAt": null,
  "current": null,
  "deviceName": null,
  "id": null,
  "lastUsedAt": null,
} satisfies Session

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as Session
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


