# IncomesApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**createIncome**](IncomesApi.md#createincome) | **POST** /v1/incomes | Registra uma receita do usuário logado |
| [**deleteIncome**](IncomesApi.md#deleteincome) | **DELETE** /v1/incomes/{id} | Exclui uma receita |
| [**getIncome**](IncomesApi.md#getincome) | **GET** /v1/incomes/{id} | Devolve uma receita |
| [**listIncomes**](IncomesApi.md#listincomes) | **GET** /v1/incomes | Lista as receitas do mês de referência, da mais recente para a mais antiga |
| [**updateIncome**](IncomesApi.md#updateincome) | **PUT** /v1/incomes/{id} | Altera uma receita |



## createIncome

> Income createIncome(incomeRequest)

Registra uma receita do usuário logado

### Example

```ts
import {
  Configuration,
  IncomesApi,
} from '@spendly/api-client';
import type { CreateIncomeRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new IncomesApi(config);

  const body = {
    // IncomeRequest
    incomeRequest: ...,
  } satisfies CreateIncomeRequest;

  try {
    const data = await api.createIncome(body);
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
| **incomeRequest** | [IncomeRequest](IncomeRequest.md) |  | |

### Return type

[**Income**](Income.md)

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


## deleteIncome

> deleteIncome(id)

Exclui uma receita

### Example

```ts
import {
  Configuration,
  IncomesApi,
} from '@spendly/api-client';
import type { DeleteIncomeRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new IncomesApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
  } satisfies DeleteIncomeRequest;

  try {
    const data = await api.deleteIncome(body);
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


## getIncome

> Income getIncome(id)

Devolve uma receita

### Example

```ts
import {
  Configuration,
  IncomesApi,
} from '@spendly/api-client';
import type { GetIncomeRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new IncomesApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
  } satisfies GetIncomeRequest;

  try {
    const data = await api.getIncome(body);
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

[**Income**](Income.md)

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


## listIncomes

> Array&lt;Income&gt; listIncomes(month)

Lista as receitas do mês de referência, da mais recente para a mais antiga

### Example

```ts
import {
  Configuration,
  IncomesApi,
} from '@spendly/api-client';
import type { ListIncomesRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new IncomesApi(config);

  const body = {
    // string
    month: 2026-12,
  } satisfies ListIncomesRequest;

  try {
    const data = await api.listIncomes(body);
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

[**Array&lt;Income&gt;**](Income.md)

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


## updateIncome

> Income updateIncome(id, incomeRequest)

Altera uma receita

### Example

```ts
import {
  Configuration,
  IncomesApi,
} from '@spendly/api-client';
import type { UpdateIncomeRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new IncomesApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // IncomeRequest
    incomeRequest: ...,
  } satisfies UpdateIncomeRequest;

  try {
    const data = await api.updateIncome(body);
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
| **incomeRequest** | [IncomeRequest](IncomeRequest.md) |  | |

### Return type

[**Income**](Income.md)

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

