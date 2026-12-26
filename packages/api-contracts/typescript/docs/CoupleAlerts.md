
# CoupleAlerts


## Properties

Name | Type
------------ | -------------
`categoryLimits` | boolean
`enabled` | boolean
`expenses` | boolean
`incomes` | boolean
`invoices` | boolean
`reserveYield` | boolean
`showAmount` | boolean

## Example

```typescript
import type { CoupleAlerts } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "categoryLimits": null,
  "enabled": null,
  "expenses": null,
  "incomes": null,
  "invoices": null,
  "reserveYield": null,
  "showAmount": null,
} satisfies CoupleAlerts

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as CoupleAlerts
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


