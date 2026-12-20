# AuthApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**confirmEmail**](AuthApi.md#confirmemailoperation) | **POST** /v1/auth/email-verification/confirm | Confirma o e-mail com o token recebido |
| [**confirmPasswordReset**](AuthApi.md#confirmpasswordresetoperation) | **POST** /v1/auth/password-reset/confirm | Troca a senha com o token recebido por e-mail |
| [**listSessions**](AuthApi.md#listsessions) | **GET** /v1/auth/sessions | Lista as sessões ativas do usuário |
| [**login**](AuthApi.md#loginoperation) | **POST** /v1/auth/login | Entra com e-mail e senha e abre uma sessão para o dispositivo |
| [**logout**](AuthApi.md#logout) | **POST** /v1/auth/logout | Encerra a sessão do dispositivo dono do refresh token |
| [**refreshTokens**](AuthApi.md#refreshtokens) | **POST** /v1/auth/refresh | Troca o refresh token por um par novo |
| [**register**](AuthApi.md#registeroperation) | **POST** /v1/auth/register | Cria a conta e envia o e-mail de verificação |
| [**requestPasswordReset**](AuthApi.md#requestpasswordreset) | **POST** /v1/auth/password-reset/request | Envia por e-mail o link para criar uma nova senha |
| [**resendVerificationEmail**](AuthApi.md#resendverificationemail) | **POST** /v1/auth/email-verification/resend | Reenvia o e-mail de verificação |
| [**revokeSession**](AuthApi.md#revokesession) | **DELETE** /v1/auth/sessions/{sessionId} | Encerra uma sessão do usuário |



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


## confirmPasswordReset

> confirmPasswordReset(confirmPasswordResetRequest)

Troca a senha com o token recebido por e-mail

O token vale uma vez. A troca encerra todas as sessões do usuário.

### Example

```ts
import {
  Configuration,
  AuthApi,
} from '@spendly/api-client';
import type { ConfirmPasswordResetOperationRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const api = new AuthApi();

  const body = {
    // ConfirmPasswordResetRequest
    confirmPasswordResetRequest: ...,
  } satisfies ConfirmPasswordResetOperationRequest;

  try {
    const data = await api.confirmPasswordReset(body);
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
| **confirmPasswordResetRequest** | [ConfirmPasswordResetRequest](ConfirmPasswordResetRequest.md) |  | |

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


## listSessions

> Array&lt;Session&gt; listSessions()

Lista as sessões ativas do usuário

### Example

```ts
import {
  Configuration,
  AuthApi,
} from '@spendly/api-client';
import type { ListSessionsRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new AuthApi(config);

  try {
    const data = await api.listSessions();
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

[**Array&lt;Session&gt;**](Session.md)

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


## login

> AuthTokens login(loginRequest)

Entra com e-mail e senha e abre uma sessão para o dispositivo

E-mail ou senha errados respondem sempre INVALID_CREDENTIALS, sem dizer qual falhou.

### Example

```ts
import {
  Configuration,
  AuthApi,
} from '@spendly/api-client';
import type { LoginOperationRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const api = new AuthApi();

  const body = {
    // LoginRequest
    loginRequest: ...,
  } satisfies LoginOperationRequest;

  try {
    const data = await api.login(body);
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

[**AuthTokens**](AuthTokens.md)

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


## logout

> logout(refreshTokenRequest)

Encerra a sessão do dispositivo dono do refresh token

### Example

```ts
import {
  Configuration,
  AuthApi,
} from '@spendly/api-client';
import type { LogoutRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const api = new AuthApi();

  const body = {
    // RefreshTokenRequest
    refreshTokenRequest: ...,
  } satisfies LogoutRequest;

  try {
    const data = await api.logout(body);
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
| **refreshTokenRequest** | [RefreshTokenRequest](RefreshTokenRequest.md) |  | |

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


## refreshTokens

> AuthTokens refreshTokens(refreshTokenRequest)

Troca o refresh token por um par novo

Cada refresh token vale uma vez. Reusar um já trocado encerra a sessão do dispositivo.

### Example

```ts
import {
  Configuration,
  AuthApi,
} from '@spendly/api-client';
import type { RefreshTokensRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const api = new AuthApi();

  const body = {
    // RefreshTokenRequest
    refreshTokenRequest: ...,
  } satisfies RefreshTokensRequest;

  try {
    const data = await api.refreshTokens(body);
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
| **refreshTokenRequest** | [RefreshTokenRequest](RefreshTokenRequest.md) |  | |

### Return type

[**AuthTokens**](AuthTokens.md)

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


## requestPasswordReset

> requestPasswordReset(passwordResetRequest)

Envia por e-mail o link para criar uma nova senha

Responde 202 exista ou não a conta, para não revelar quem está cadastrado.

### Example

```ts
import {
  Configuration,
  AuthApi,
} from '@spendly/api-client';
import type { RequestPasswordResetRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const api = new AuthApi();

  const body = {
    // PasswordResetRequest
    passwordResetRequest: ...,
  } satisfies RequestPasswordResetRequest;

  try {
    const data = await api.requestPasswordReset(body);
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
| **passwordResetRequest** | [PasswordResetRequest](PasswordResetRequest.md) |  | |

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


## revokeSession

> revokeSession(sessionId)

Encerra uma sessão do usuário

O access token da sessão encerrada continua válido até vencer (no máximo 15 minutos).

### Example

```ts
import {
  Configuration,
  AuthApi,
} from '@spendly/api-client';
import type { RevokeSessionRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new AuthApi(config);

  const body = {
    // string
    sessionId: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
  } satisfies RevokeSessionRequest;

  try {
    const data = await api.revokeSession(body);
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
| **sessionId** | `string` |  | [Defaults to `undefined`] |

### Return type

`void` (Empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **204** | No Content |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)

