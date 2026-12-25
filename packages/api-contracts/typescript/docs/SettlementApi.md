# SettlementApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**createSettlementPayment**](SettlementApi.md#createsettlementpayment) | **POST** /v1/shared-account/settlement/payments | Registra um acerto entre os dois do casal |
| [**deleteSettlementPayment**](SettlementApi.md#deletesettlementpayment) | **DELETE** /v1/shared-account/settlement/payments/{id} | Remove um acerto registrado |
| [**getSettlement**](SettlementApi.md#getsettlement) | **GET** /v1/shared-account/settlement | Devolve o acerto de contas do casal no mês |
| [**updateSettlementSettings**](SettlementApi.md#updatesettlementsettings) | **PUT** /v1/shared-account/settlement/settings | Liga ou desliga o acerto e define a regra de divisão |



## createSettlementPayment

> createSettlementPayment(settlementPaymentRequest)

Registra um acerto entre os dois do casal

O pagamento abate o saldo do mês informado. payerId precisa ser integrante (INVALID_PAYER).

### Example

```ts
import {
  Configuration,
  SettlementApi,
} from '@spendly/api-client';
import type { CreateSettlementPaymentRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SettlementApi(config);

  const body = {
    // SettlementPaymentRequest
    settlementPaymentRequest: ...,
  } satisfies CreateSettlementPaymentRequest;

  try {
    const data = await api.createSettlementPayment(body);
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
| **settlementPaymentRequest** | [SettlementPaymentRequest](SettlementPaymentRequest.md) |  | |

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


## deleteSettlementPayment

> deleteSettlementPayment(id)

Remove um acerto registrado

### Example

```ts
import {
  Configuration,
  SettlementApi,
} from '@spendly/api-client';
import type { DeleteSettlementPaymentRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SettlementApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
  } satisfies DeleteSettlementPaymentRequest;

  try {
    const data = await api.deleteSettlementPayment(body);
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


## getSettlement

> Settlement getSettlement(month)

Devolve o acerto de contas do casal no mês

Soma o que cada integrante pagou nas despesas do casal que vencem no mês, divide pela regra em vigor e desconta os acertos já registrados para o mês. Sem conta compartilhada, responde NOT_FOUND.

### Example

```ts
import {
  Configuration,
  SettlementApi,
} from '@spendly/api-client';
import type { GetSettlementRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SettlementApi(config);

  const body = {
    // string
    month: 2026-12,
  } satisfies GetSettlementRequest;

  try {
    const data = await api.getSettlement(body);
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
| **month** | `string` |  | [Defaults to `undefined`] |

### Return type

[**Settlement**](Settlement.md)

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


## updateSettlementSettings

> updateSettlementSettings(settlementSettingsRequest)

Liga ou desliga o acerto e define a regra de divisão

Qualquer integrante pode alterar. Com split, grava a regra a partir de effectiveFrom, sem mexer nas regras de meses anteriores.

### Example

```ts
import {
  Configuration,
  SettlementApi,
} from '@spendly/api-client';
import type { UpdateSettlementSettingsRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SettlementApi(config);

  const body = {
    // SettlementSettingsRequest
    settlementSettingsRequest: ...,
  } satisfies UpdateSettlementSettingsRequest;

  try {
    const data = await api.updateSettlementSettings(body);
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
| **settlementSettingsRequest** | [SettlementSettingsRequest](SettlementSettingsRequest.md) |  | |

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

