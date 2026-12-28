
# PendingIncome

Receita com data futura que ainda não foi marcada como recebida

## Properties

Name | Type
------------ | -------------
`amountCents` | number
`date` | Date
`description` | string
`id` | string

## Example

```typescript
import type { PendingIncome } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "amountCents": null,
  "date": null,
  "description": null,
  "id": null,
} satisfies PendingIncome

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as PendingIncome
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


