
# ForecastShares

Participação de cada parte no total considerado (receita, ou a soma das partes se faltar dinheiro), em pontos-base somando 10000

## Properties

Name | Type
------------ | -------------
`balanceBasisPoints` | number
`spentBasisPoints` | number
`transfersBasisPoints` | number
`upcomingFixedBasisPoints` | number
`upcomingInstallmentsBasisPoints` | number

## Example

```typescript
import type { ForecastShares } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "balanceBasisPoints": null,
  "spentBasisPoints": null,
  "transfersBasisPoints": null,
  "upcomingFixedBasisPoints": null,
  "upcomingInstallmentsBasisPoints": null,
} satisfies ForecastShares

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as ForecastShares
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


