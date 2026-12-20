
# MonthDistribution


## Properties

Name | Type
------------ | -------------
`byCategory` | [Array&lt;CategoryShare&gt;](CategoryShare.md)
`byPaymentMethod` | [Array&lt;PaymentMethodShare&gt;](PaymentMethodShare.md)
`month` | string
`totalCents` | number

## Example

```typescript
import type { MonthDistribution } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "byCategory": null,
  "byPaymentMethod": null,
  "month": 2026-12,
  "totalCents": null,
} satisfies MonthDistribution

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as MonthDistribution
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


