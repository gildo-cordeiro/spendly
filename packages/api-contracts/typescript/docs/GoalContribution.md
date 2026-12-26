
# GoalContribution


## Properties

Name | Type
------------ | -------------
`amountCents` | number
`automatic` | boolean
`createdAt` | Date
`date` | Date
`id` | string
`kind` | string
`note` | string
`registeredBy` | string
`registeredByName` | string

## Example

```typescript
import type { GoalContribution } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": null,
  "automatic": null,
  "createdAt": null,
  "date": null,
  "id": null,
  "kind": null,
  "note": null,
  "registeredBy": null,
  "registeredByName": null,
} satisfies GoalContribution

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as GoalContribution
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


