# SharedAccountApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**acceptSharedAccountInvitation**](SharedAccountApi.md#acceptsharedaccountinvitation) | **POST** /v1/shared-account/invitations/accept | Aceita o convite e entra na conta compartilhada |
| [**cancelSharedAccountInvitation**](SharedAccountApi.md#cancelsharedaccountinvitation) | **DELETE** /v1/shared-account/invitations/{id} | Cancela um convite pendente |
| [**createSharedAccount**](SharedAccountApi.md#createsharedaccount) | **POST** /v1/shared-account | Cria a conta compartilhada |
| [**declineSharedAccountInvitation**](SharedAccountApi.md#declinesharedaccountinvitation) | **POST** /v1/shared-account/invitations/decline | Recusa o convite |
| [**getSharedAccount**](SharedAccountApi.md#getsharedaccount) | **GET** /v1/shared-account | Devolve a conta compartilhada do usuário logado |
| [**inspectSharedAccountInvitation**](SharedAccountApi.md#inspectsharedaccountinvitation) | **POST** /v1/shared-account/invitations/inspect | Mostra quem convidou e para qual conta, antes de aceitar |
| [**inviteToSharedAccount**](SharedAccountApi.md#invitetosharedaccount) | **POST** /v1/shared-account/invitations | Convida uma pessoa por e-mail para a conta compartilhada |
| [**leaveSharedAccount**](SharedAccountApi.md#leavesharedaccount) | **DELETE** /v1/shared-account/membership | Sai da conta compartilhada |
| [**listSharedAccountInvitations**](SharedAccountApi.md#listsharedaccountinvitations) | **GET** /v1/shared-account/invitations | Lista os convites pendentes da conta |



## acceptSharedAccountInvitation

> SharedAccount acceptSharedAccountInvitation(invitationTokenRequest)

Aceita o convite e entra na conta compartilhada

Exige login com o e-mail convidado. Respostas: INVALID_INVITATION, ALREADY_IN_SHARED_ACCOUNT e SHARED_ACCOUNT_FULL.

### Example

```ts
import {
  Configuration,
  SharedAccountApi,
} from '@spendly/api-client';
import type { AcceptSharedAccountInvitationRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SharedAccountApi(config);

  const body = {
    // InvitationTokenRequest
    invitationTokenRequest: ...,
  } satisfies AcceptSharedAccountInvitationRequest;

  try {
    const data = await api.acceptSharedAccountInvitation(body);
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
| **invitationTokenRequest** | [InvitationTokenRequest](InvitationTokenRequest.md) |  | |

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
| **200** | OK |  -  |
| **0** | Erro em Problem Details (RFC 9457) |  -  |

[[Back to top]](#) [[Back to API list]](../README.md#api-endpoints) [[Back to Model list]](../README.md#models) [[Back to README]](../README.md)


## cancelSharedAccountInvitation

> cancelSharedAccountInvitation(id)

Cancela um convite pendente

### Example

```ts
import {
  Configuration,
  SharedAccountApi,
} from '@spendly/api-client';
import type { CancelSharedAccountInvitationRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SharedAccountApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
  } satisfies CancelSharedAccountInvitationRequest;

  try {
    const data = await api.cancelSharedAccountInvitation(body);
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
| **id** | `string` |  | [Defaults to `undefined`] |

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


## createSharedAccount

> SharedAccount createSharedAccount(sharedAccountRequest)

Cria a conta compartilhada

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


## declineSharedAccountInvitation

> declineSharedAccountInvitation(invitationTokenRequest)

Recusa o convite

### Example

```ts
import {
  Configuration,
  SharedAccountApi,
} from '@spendly/api-client';
import type { DeclineSharedAccountInvitationRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SharedAccountApi(config);

  const body = {
    // InvitationTokenRequest
    invitationTokenRequest: ...,
  } satisfies DeclineSharedAccountInvitationRequest;

  try {
    const data = await api.declineSharedAccountInvitation(body);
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
| **invitationTokenRequest** | [InvitationTokenRequest](InvitationTokenRequest.md) |  | |

### Return type

`void` (Empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: `application/json`
- **Accept**: `application/problem+json`


### HTTP response details
| Status code | Description | Response headers |
|-------------|-------------|------------------|
| **204** | No Content |  -  |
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


## inspectSharedAccountInvitation

> InvitationPreview inspectSharedAccountInvitation(invitationTokenRequest)

Mostra quem convidou e para qual conta, antes de aceitar

Só funciona para quem está logado com o e-mail convidado; senão, INVALID_INVITATION.

### Example

```ts
import {
  Configuration,
  SharedAccountApi,
} from '@spendly/api-client';
import type { InspectSharedAccountInvitationRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SharedAccountApi(config);

  const body = {
    // InvitationTokenRequest
    invitationTokenRequest: ...,
  } satisfies InspectSharedAccountInvitationRequest;

  try {
    const data = await api.inspectSharedAccountInvitation(body);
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
| **invitationTokenRequest** | [InvitationTokenRequest](InvitationTokenRequest.md) |  | |

### Return type

[**InvitationPreview**](InvitationPreview.md)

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


## inviteToSharedAccount

> SharedAccountInvitation inviteToSharedAccount(invitationRequest)

Convida uma pessoa por e-mail para a conta compartilhada

A resposta é a mesma exista ou não conta com o e-mail. Um novo convite cancela o pendente. Respostas: SHARED_ACCOUNT_FULL (já são duas pessoas) e INVITATION_TOO_SOON.

### Example

```ts
import {
  Configuration,
  SharedAccountApi,
} from '@spendly/api-client';
import type { InviteToSharedAccountRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SharedAccountApi(config);

  const body = {
    // InvitationRequest
    invitationRequest: ...,
  } satisfies InviteToSharedAccountRequest;

  try {
    const data = await api.inviteToSharedAccount(body);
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
| **invitationRequest** | [InvitationRequest](InvitationRequest.md) |  | |

### Return type

[**SharedAccountInvitation**](SharedAccountInvitation.md)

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


## leaveSharedAccount

> leaveSharedAccount()

Sai da conta compartilhada

Qualquer integrante pode sair quando quiser. Perde o acesso à conta, mantém os registros pessoais, e os registros da conta ficam com quem permanece. Convites pendentes feitos por quem sai são cancelados. Sem conta, responde NOT_FOUND.

### Example

```ts
import {
  Configuration,
  SharedAccountApi,
} from '@spendly/api-client';
import type { LeaveSharedAccountRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SharedAccountApi(config);

  try {
    const data = await api.leaveSharedAccount();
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


## listSharedAccountInvitations

> Array&lt;SharedAccountInvitation&gt; listSharedAccountInvitations()

Lista os convites pendentes da conta

### Example

```ts
import {
  Configuration,
  SharedAccountApi,
} from '@spendly/api-client';
import type { ListSharedAccountInvitationsRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SharedAccountApi(config);

  try {
    const data = await api.listSharedAccountInvitations();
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

[**Array&lt;SharedAccountInvitation&gt;**](SharedAccountInvitation.md)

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

