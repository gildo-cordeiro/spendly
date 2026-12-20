
# PreferencesRequest

Altera só os campos enviados; ao menos um é obrigatório

## Properties

Name | Type
------------ | -------------
`incomeTrackingEnabled` | boolean
`mascot` | [MascotPreferenceRequest](MascotPreferenceRequest.md)

## Example

```typescript
import type { PreferencesRequest } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "incomeTrackingEnabled": null,
  "mascot": null,
} satisfies PreferencesRequest

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as PreferencesRequest
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


