
# MoodCriteria

Limites usados na avaliação, em pontos-base do que foi planejado

## Properties

Name | Type
------------ | -------------
`goalToleranceBasisPoints` | number
`healthyBasisPoints` | number
`nearLimitBasisPoints` | number

## Example

```typescript
import type { MoodCriteria } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "goalToleranceBasisPoints": null,
  "healthyBasisPoints": null,
  "nearLimitBasisPoints": null,
} satisfies MoodCriteria

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as MoodCriteria
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


