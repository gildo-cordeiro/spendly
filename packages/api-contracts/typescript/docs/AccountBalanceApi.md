# AccountBalanceApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**getAccountBalance**](AccountBalanceApi.md#getaccountbalance) | **GET** /v1/account-balance | Diz se o ponto de partida do saldo da conta já foi informado |
| [**startAccountBalance**](AccountBalanceApi.md#startaccountbalanceoperation) | **PUT** /v1/account-balance | Informa o saldo da conta hoje, o ponto de partida; daí em diante o saldo é calculado pelos lançamentos |



## getAccountBalance

> AccountBalance getAccountBalance(profile)

Diz se o ponto de partida do saldo da conta já foi informado

### Example

```ts
import {
  Configuration,
  AccountBalanceApi,
} from '@spendly/api-client';
import type { GetAccountBalanceRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new AccountBalanceApi(config);

  const body = {
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies GetAccountBalanceRequest;

  try {
    const data = await api.getAccountBalance(body);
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
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**AccountBalance**](AccountBalance.md)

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


## startAccountBalance

> AccountBalance startAccountBalance(startAccountBalanceRequest, profile)

Informa o saldo da conta hoje, o ponto de partida; daí em diante o saldo é calculado pelos lançamentos

### Example

```ts
import {
  Configuration,
  AccountBalanceApi,
} from '@spendly/api-client';
import type { StartAccountBalanceOperationRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new AccountBalanceApi(config);

  const body = {
    // StartAccountBalanceRequest
    startAccountBalanceRequest: ...,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies StartAccountBalanceOperationRequest;

  try {
    const data = await api.startAccountBalance(body);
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
| **startAccountBalanceRequest** | [StartAccountBalanceRequest](StartAccountBalanceRequest.md) |  | |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**AccountBalance**](AccountBalance.md)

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

