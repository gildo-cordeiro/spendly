
# ScheduleCardTotal


## Properties

Name | Type
------------ | -------------
`cardId` | string
`endingCents` | number
`endingCount` | number
`pendingCents` | number
`totalCents` | number

## Example

```typescript
import type { ScheduleCardTotal } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "cardId": null,
  "endingCents": null,
  "endingCount": null,
  "pendingCents": null,
  "totalCents": null,
} satisfies ScheduleCardTotal

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as ScheduleCardTotal
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


