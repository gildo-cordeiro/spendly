# AuthApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**confirmEmail**](AuthApi.md#confirmemailoperation) | **POST** /v1/auth/email-verification/confirm | Confirma o e-mail com o token recebido |
| [**register**](AuthApi.md#registeroperation) | **POST** /v1/auth/register | Cria a conta e envia o e-mail de verificação |
| [**resendVerificationEmail**](AuthApi.md#resendverificationemail) | **POST** /v1/auth/email-verification/resend | Reenvia o e-mail de verificação |



## confirmEmail

> confirmEmail(confirmEmailRequest)

Confirma o e-mail com o token recebido

### Example

```ts
import {
  Configuration,
  AuthApi,
} from '@spendly/api-client';
import type { ConfirmEmailOperationRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const api = new AuthApi();

  const body = {
    // ConfirmEmailRequest
    confirmEmailRequest: ...,
  } satisfies ConfirmEmailOperationRequest;

  try {
    const data = await api.confirmEmail(body);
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
| **confirmEmailRequest** | [ConfirmEmailRequest](ConfirmEmailRequest.md) |  | |

### Return type

`void` (Empty response body)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: `application/json`
- **Accept**: `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **204** | No Content |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## register

> User register(registerRequest)

Cria a conta e envia o e-mail de verificação

### Example

```ts
import {
  Configuration,
  AuthApi,
} from '@spendly/api-client';
import type { RegisterOperationRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const api = new AuthApi();

  const body = {
    // RegisterRequest
    registerRequest: ...,
  } satisfies RegisterOperationRequest;

  try {
    const data = await api.register(body);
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
| **registerRequest** | [RegisterRequest](RegisterRequest.md) |  | |

### Return type

[**User**](User.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: `application/json`
- **Accept**: `application/json`, `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **201** | Created |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## resendVerificationEmail

> resendVerificationEmail(resendVerificationRequest)

Reenvia o e-mail de verificação

Responde 202 exista ou não a conta, para não revelar quem está cadastrado.

### Example

```ts
import {
  Configuration,
  AuthApi,
} from '@spendly/api-client';
import type { ResendVerificationEmailRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const api = new AuthApi();

  const body = {
    // ResendVerificationRequest
    resendVerificationRequest: ...,
  } satisfies ResendVerificationEmailRequest;

  try {
    const data = await api.resendVerificationEmail(body);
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
| **resendVerificationRequest** | [ResendVerificationRequest](ResendVerificationRequest.md) |  | |

### Return type

`void` (Empty response body)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: `application/json`
- **Accept**: `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **202** | Accepted |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)

