
# Mood


## Properties

Name | Type
------------ | -------------
`criteria` | [MoodCriteria](MoodCriteria.md)
`message` | string
`month` | string
`mood` | string
`reasons` | [Array&lt;MoodReason&gt;](MoodReason.md)

## Example

```typescript
import type { Mood } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "criteria": null,
  "message": null,
  "month": 2026-12,
  "mood": null,
  "reasons": null,
} satisfies Mood

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as Mood
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


