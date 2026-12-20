
# MoodReason


## Properties

Name | Type
------------ | -------------
`code` | string
`message` | string
`usedBasisPoints` | number

## Example

```typescript
import type { MoodReason } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "code": null,
  "message": null,
  "usedBasisPoints": null,
} satisfies MoodReason

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as MoodReason
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


