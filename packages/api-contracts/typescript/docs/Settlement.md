
# Settlement

Acerto de contas do casal em um mês

## Properties

Name | Type
------------ | -------------
`creditor` | [SettlementPerson](SettlementPerson.md)
`debtor` | [SettlementPerson](SettlementPerson.md)
`enabled` | boolean
`expenses` | [Array&lt;SettlementExpense&gt;](SettlementExpense.md)
`members` | [Array&lt;SettlementMember&gt;](SettlementMember.md)
`month` | string
`owedCents` | number
`payments` | [Array&lt;SettlementPayment&gt;](SettlementPayment.md)
`people` | [Array&lt;SettlementPerson&gt;](SettlementPerson.md)
`rule` | [SettlementRule](SettlementRule.md)
`totalCents` | number

## Example

```typescript
import type { Settlement } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "creditor": null,
  "debtor": null,
  "enabled": null,
  "expenses": null,
  "members": null,
  "month": 2026-12,
  "owedCents": null,
  "payments": null,
  "people": null,
  "rule": null,
  "totalCents": null,
} satisfies Settlement

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as Settlement
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


