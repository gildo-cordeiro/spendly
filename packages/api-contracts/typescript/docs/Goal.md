
# Goal


## Properties

Name | Type
------------ | -------------
`archived` | boolean
`createdAt` | Date
`deadline` | Date
`id` | string
`name` | string
`progressBasisPoints` | number
`remainingCents` | number
`savedCents` | number
`status` | string
`targetCents` | number

## Example

```typescript
import type { Goal } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "archived": null,
  "createdAt": null,
  "deadline": null,
  "id": null,
  "name": null,
  "progressBasisPoints": null,
  "remainingCents": null,
  "savedCents": null,
  "status": null,
  "targetCents": null,
} satisfies Goal

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as Goal
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


