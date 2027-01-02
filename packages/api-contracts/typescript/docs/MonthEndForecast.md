
# MonthEndForecast


## Properties

Name | Type
------------ | -------------
`balanceCents` | number
`dailyTotals` | [Array&lt;ForecastDayTotal&gt;](ForecastDayTotal.md)
`incomeCents` | number
`overdueCents` | number
`periods` | [Array&lt;ForecastPeriod&gt;](ForecastPeriod.md)
`shares` | [ForecastShares](ForecastShares.md)
`spentCents` | number
`transfersCents` | number
`upcoming` | [Array&lt;ForecastItem&gt;](ForecastItem.md)
`upcomingFixedCents` | number
`upcomingInstallmentsCents` | number
`upcomingTotalCents` | number

## Example

```typescript
import type { MonthEndForecast } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "balanceCents": null,
  "dailyTotals": null,
  "incomeCents": null,
  "overdueCents": null,
  "periods": null,
  "shares": null,
  "spentCents": null,
  "transfersCents": null,
  "upcoming": null,
  "upcomingFixedCents": null,
  "upcomingInstallmentsCents": null,
  "upcomingTotalCents": null,
} satisfies MonthEndForecast

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as MonthEndForecast
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


