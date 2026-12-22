
# ConnectorAuthorizationPreview


## Properties

Name | Type
------------ | -------------
`clientName` | string
`permissions` | Array&lt;string&gt;
`redirectHost` | string
`redirectUri` | string

## Example

```typescript
import type { ConnectorAuthorizationPreview } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "clientName": null,
  "permissions": null,
  "redirectHost": null,
  "redirectUri": null,
} satisfies ConnectorAuthorizationPreview

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as ConnectorAuthorizationPreview
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


