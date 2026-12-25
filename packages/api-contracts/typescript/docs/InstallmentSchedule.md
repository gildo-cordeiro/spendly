
# InstallmentSchedule


## Properties

Name | Type
------------ | -------------
`cards` | [Array&lt;Card&gt;](Card.md)
`from` | string
`months` | [Array&lt;ScheduleMonth&gt;](ScheduleMonth.md)
`purchases` | [Array&lt;SchedulePurchase&gt;](SchedulePurchase.md)

## Example

```typescript
import type { InstallmentSchedule } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "cards": null,
  "from": 2026-12,
  "months": null,
  "purchases": null,
} satisfies InstallmentSchedule

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as InstallmentSchedule
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


