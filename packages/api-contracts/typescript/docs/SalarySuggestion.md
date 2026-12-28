
# SalarySuggestion

Receita fixa da categoria Salário que pode virar dia de salário

## Properties

Name | Type
------------ | -------------
`amountCents` | number
`day` | number
`description` | string
`used` | boolean

## Example

```typescript
import type { SalarySuggestion } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": null,
  "day": null,
  "description": null,
  "used": null,
} satisfies SalarySuggestion

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as SalarySuggestion
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


