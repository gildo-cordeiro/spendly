# ConnectorsApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**decideConnectorAuthorization**](ConnectorsApi.md#decideconnectorauthorization) | **POST** /v1/oauth/consent | Autoriza ou recusa o aplicativo e devolve o endereço de retorno |
| [**previewConnectorAuthorization**](ConnectorsApi.md#previewconnectorauthorization) | **GET** /v1/oauth/consent | Mostra quem pede acesso à conta e o que será liberado |



## decideConnectorAuthorization

> ConnectorAuthorizationResult decideConnectorAuthorization(connectorAuthorizationDecision)

Autoriza ou recusa o aplicativo e devolve o endereço de retorno

Só vale com a escolha explícita do usuário logado; ter sessão aberta não autoriza nada.

### Example

```ts
import {
  Configuration,
  ConnectorsApi,
} from '@spendly/api-client';
import type { DecideConnectorAuthorizationRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new ConnectorsApi(config);

  const body = {
    // ConnectorAuthorizationDecision
    connectorAuthorizationDecision: ...,
  } satisfies DecideConnectorAuthorizationRequest;

  try {
    const data = await api.decideConnectorAuthorization(body);
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **connectorAuthorizationDecision** | [ConnectorAuthorizationDecision](ConnectorAuthorizationDecision.md) |  | |

### Return type

[**ConnectorAuthorizationResult**](ConnectorAuthorizationResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: `application/json`
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | OK |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## previewConnectorAuthorization

> ConnectorAuthorizationPreview previewConnectorAuthorization(clientId, redirectUri, responseType, codeChallenge, codeChallengeMethod, state)

Mostra quem pede acesso à conta e o que será liberado

Valida o pedido de conexão (aplicativo registrado, redirectUri exato, PKCE S256). INVALID_OAUTH_REQUEST quando algo não confere.

### Example

```ts
import {
  Configuration,
  ConnectorsApi,
} from '@spendly/api-client';
import type { PreviewConnectorAuthorizationRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new ConnectorsApi(config);

  const body = {
    // string
    clientId: clientId_example,
    // string
    redirectUri: redirectUri_example,
    // string
    responseType: responseType_example,
    // string
    codeChallenge: codeChallenge_example,
    // string
    codeChallengeMethod: codeChallengeMethod_example,
    // string (optional)
    state: state_example,
  } satisfies PreviewConnectorAuthorizationRequest;

  try {
    const data = await api.previewConnectorAuthorization(body);
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```

### Parameters


| Name | Type | Description  | Notes |
|------------- | ------------- | ------------- | -------------|
| **clientId** | `string` |  | [Defaults to `undefined`] |
| **redirectUri** | `string` |  | [Defaults to `undefined`] |
| **responseType** | `string` |  | [Defaults to `undefined`] |
| **codeChallenge** | `string` |  | [Defaults to `undefined`] |
| **codeChallengeMethod** | `string` |  | [Defaults to `undefined`] |
| **state** | `string` |  | [Optional] [Defaults to `undefined`] |

### Return type

[**ConnectorAuthorizationPreview**](ConnectorAuthorizationPreview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | OK |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)

