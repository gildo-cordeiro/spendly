
# MonthlySummary


## Properties

Name | Type
------------ | -------------
`availableBalanceCents` | number
`budget` | [BudgetStatus](BudgetStatus.md)
`byBudgetGroup` | [Array&lt;BudgetGroupShare&gt;](BudgetGroupShare.md)
`byCategory` | [Array&lt;CategoryShare&gt;](CategoryShare.md)
`byRegistrant` | [Array&lt;RegistrantShare&gt;](RegistrantShare.md)
`committedCents` | number
`forecast` | [MonthEndForecast](MonthEndForecast.md)
`incomeCents` | number
`month` | string
`nextMonth` | string
`nextMonthInstallments` | [NextMonthInstallments](NextMonthInstallments.md)
`nextMonthRecurring` | [NextMonthRecurring](NextMonthRecurring.md)
`paidCents` | number
`pendingCents` | number
`previousMonth` | string
`spendable` | [Spendable](Spendable.md)
`spendableSetupPending` | boolean
`totalCents` | number
`transfersCents` | number
`upcomingInstallments` | [Array&lt;UpcomingInstallment&gt;](UpcomingInstallment.md)

## Example

```typescript
import type { MonthlySummary } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "availableBalanceCents": null,
  "budget": null,
  "byBudgetGroup": null,
  "byCategory": null,
  "byRegistrant": null,
  "committedCents": null,
  "forecast": null,
  "incomeCents": null,
  "month": 2026-12,
  "nextMonth": 2026-12,
  "nextMonthInstallments": null,
  "nextMonthRecurring": null,
  "paidCents": null,
  "pendingCents": null,
  "previousMonth": 2026-12,
  "spendable": null,
  "spendableSetupPending": null,
  "totalCents": null,
  "transfersCents": null,
  "upcomingInstallments": null,
} satisfies MonthlySummary

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as MonthlySummary
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


