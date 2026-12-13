# AuthWebApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**webLogin**](AuthWebApi.md#weblogin) | **POST** /v1/auth/web/login | Login da web: devolve o access token e grava o refresh token no cookie spendly_refresh |
| [**webLogout**](AuthWebApi.md#weblogout) | **POST** /v1/auth/web/logout | Encerra a sessão do cookie spendly_refresh e apaga o cookie |
| [**webRefresh**](AuthWebApi.md#webrefresh) | **POST** /v1/auth/web/refresh | Troca o refresh token do cookie spendly_refresh por um access token novo e um cookie novo |



## webLogin

> WebAuthTokens webLogin(loginRequest)

Login da web: devolve o access token e grava o refresh token no cookie spendly_refresh

E-mail ou senha errados respondem sempre INVALID_CREDENTIALS, sem dizer qual falhou. Um cookie de sessão anterior neste navegador tem a sessão encerrada.

### Example

```ts
import {
  Configuration,
  AuthWebApi,
} from '@spendly/api-client';
import type { WebLoginRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const api = new AuthWebApi();

  const body = {
    // LoginRequest
    loginRequest: ...,
  } satisfies WebLoginRequest;

  try {
    const data = await api.webLogin(body);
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
| **loginRequest** | [LoginRequest](LoginRequest.md) |  | |

### Return type

[**WebAuthTokens**](WebAuthTokens.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: `application/json`
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | OK |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## webLogout

> webLogout()

Encerra a sessão do cookie spendly_refresh e apaga o cookie

### Example

```ts
import {
  Configuration,
  AuthWebApi,
} from '@spendly/api-client';
import type { WebLogoutRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const api = new AuthWebApi();

  try {
    const data = await api.webLogout();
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

`void` (Empty response body)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **204** | No Content |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## webRefresh

> WebAuthTokens webRefresh()

Troca o refresh token do cookie spendly_refresh por um access token novo e um cookie novo

Cada refresh token vale uma vez. Reusar um já trocado encerra a sessão do dispositivo. Sem cookie ou com cookie inválido responde INVALID_REFRESH_TOKEN e apaga o cookie.

### Example

```ts
import {
  Configuration,
  AuthWebApi,
} from '@spendly/api-client';
import type { WebRefreshRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const api = new AuthWebApi();

  try {
    const data = await api.webRefresh();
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

[**WebAuthTokens**](WebAuthTokens.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **200** | OK |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)

