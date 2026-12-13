
# ApiProblem


## Properties

Name | Type
------------ | -------------
`code` | [ErrorCode](ErrorCode.md)
`detail` | string
`errors` | [Array&lt;FieldViolation&gt;](FieldViolation.md)
`instance` | string
`status` | number
`title` | string
`type` | string

## Example

```typescript
import type { ApiProblem } from '@spendly/api-client'

// TODO: Update the object below with actual values
const example = {
  "code": null,
  "detail": null,
  "errors": null,
  "instance": null,
  "status": null,
  "title": null,
  "type": null,
} satisfies ApiProblem

console.log(example)

// Convert the instance to a JSON string
const exampleJSON: string = JSON.stringify(example)
console.log(exampleJSON)

// Parse the JSON string back to an object
const exampleParsed = JSON.parse(exampleJSON) as ApiProblem
console.log(exampleParsed)
```

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


