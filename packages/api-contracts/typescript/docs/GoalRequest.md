
# GoalRequest


## Properties

Name | Type
------------ | -------------
`cdiPercent` | number
`deadline` | Date
`emergencyReserve` | boolean
`name` | string
`reserveTargetMonths` | number
`targetCents` | number

## Example

```typescript
import type { GoalRequest } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "cdiPercent": null,
  "deadline": null,
  "emergencyReserve": null,
  "name": null,
  "reserveTargetMonths": null,
  "targetCents": 1000000,
} satisfies GoalRequest

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as GoalRequest
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


