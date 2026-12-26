
# YieldEstimate

Estimativa do rendimento líquido da reserva desde o último ajuste; não entra no saldo do mês

## Properties

Name | Type
------------ | -------------
`cdiAnnualBasisPoints` | number
`cdiPercent` | number
`grossCents` | number
`iofCents` | number
`irCents` | number
`netCents` | number
`ratesUpTo` | Date
`sinceDate` | Date

## Example

```typescript
import type { YieldEstimate } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "cdiAnnualBasisPoints": null,
  "cdiPercent": null,
  "grossCents": null,
  "iofCents": null,
  "irCents": null,
  "netCents": null,
  "ratesUpTo": null,
  "sinceDate": null,
} satisfies YieldEstimate

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as YieldEstimate
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


