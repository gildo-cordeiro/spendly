
# GoalDetail


## Properties

Name | Type
------------ | -------------
`contributions` | [Array&lt;GoalContribution&gt;](GoalContribution.md)
`goal` | [Goal](Goal.md)

## Example

```typescript
import type { GoalDetail } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "contributions": null,
  "goal": null,
} satisfies GoalDetail

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as GoalDetail
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


