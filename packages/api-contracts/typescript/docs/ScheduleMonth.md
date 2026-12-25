
# ScheduleMonth


## Properties

Name | Type
------------ | -------------
`byCard` | [Array&lt;ScheduleCardTotal&gt;](ScheduleCardTotal.md)
`endingCents` | number
`endingCount` | number
`items` | [Array&lt;ScheduleItem&gt;](ScheduleItem.md)
`month` | string
`pendingCents` | number
`totalCents` | number

## Example

```typescript
import type { ScheduleMonth } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "byCard": null,
  "endingCents": null,
  "endingCount": null,
  "items": null,
  "month": 2026-12,
  "pendingCents": null,
  "totalCents": null,
} satisfies ScheduleMonth

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as ScheduleMonth
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


