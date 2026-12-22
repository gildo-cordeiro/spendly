
# ConnectorAuthorizationDecision


## Properties

Name | Type
------------ | -------------
`approve` | boolean
`request` | [ConnectorAuthorizationRequest](ConnectorAuthorizationRequest.md)

## Example

```typescript
import type { ConnectorAuthorizationDecision } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "approve": null,
  "request": null,
} satisfies ConnectorAuthorizationDecision

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as ConnectorAuthorizationDecision
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


