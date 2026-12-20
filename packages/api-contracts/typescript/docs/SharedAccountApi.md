# SharedAccountApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**createSharedAccount**](SharedAccountApi.md#createsharedaccount) | **POST** /v1/shared-account | Cria a conta compartilhada; quem cria vira administrador |
| [**getSharedAccount**](SharedAccountApi.md#getsharedaccount) | **GET** /v1/shared-account | Devolve a conta compartilhada do usuário logado |



## createSharedAccount

> SharedAccount createSharedAccount(sharedAccountRequest)

Cria a conta compartilhada; quem cria vira administrador

Cada usuário participa de no máximo uma conta. Se já participa, responde ALREADY_IN_SHARED_ACCOUNT.

### Example

```ts
import {
  Configuration,
  SharedAccountApi,
} from '@spendly/api-client';
import type { CreateSharedAccountRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SharedAccountApi(config);

  const body = {
    // SharedAccountRequest
    sharedAccountRequest: ...,
  } satisfies CreateSharedAccountRequest;

  try {
    const data = await api.createSharedAccount(body);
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
| **sharedAccountRequest** | [SharedAccountRequest](SharedAccountRequest.md) |  | |

### Return type

[**SharedAccount**](SharedAccount.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: `application/json`
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **201** | Created |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## getSharedAccount

> SharedAccount getSharedAccount()

Devolve a conta compartilhada do usuário logado

Responde NOT_FOUND quando o usuário não participa de nenhuma conta compartilhada.

### Example

```ts
import {
  Configuration,
  SharedAccountApi,
} from '@spendly/api-client';
import type { GetSharedAccountRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SharedAccountApi(config);

  try {
    const data = await api.getSharedAccount();
    console.log(data);
  } catch (error) {
    console.error(error);
  }
}

// Run the test
example().catch(console.error);
```

### Parameters

This endpoint does not need any parameter.

### Return type

[**SharedAccount**](SharedAccount.md)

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

