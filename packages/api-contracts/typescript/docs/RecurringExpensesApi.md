# RecurringExpensesApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**activateRecurringExpense**](RecurringExpensesApi.md#activaterecurringexpense) | **POST** /v1/recurring-expenses/{id}/activate | Reativa uma despesa fixa desativada |
| [**createRecurringExpense**](RecurringExpensesApi.md#createrecurringexpense) | **POST** /v1/recurring-expenses | Cria uma despesa fixa no perfil ativo |
| [**deactivateRecurringExpense**](RecurringExpensesApi.md#deactivaterecurringexpense) | **POST** /v1/recurring-expenses/{id}/deactivate | Desativa a despesa fixa; ela sai da previsão |
| [**getRecurringExpense**](RecurringExpensesApi.md#getrecurringexpense) | **GET** /v1/recurring-expenses/{id} | Devolve uma despesa fixa |
| [**listRecurringExpenses**](RecurringExpensesApi.md#listrecurringexpenses) | **GET** /v1/recurring-expenses | Lista as despesas fixas do perfil ativo, por dia de vencimento |
| [**updateRecurringExpense**](RecurringExpensesApi.md#updaterecurringexpense) | **PUT** /v1/recurring-expenses/{id} | Altera uma despesa fixa |



## activateRecurringExpense

> RecurringExpense activateRecurringExpense(id, profile)

Reativa uma despesa fixa desativada

### Example

```ts
import {
  Configuration,
  RecurringExpensesApi,
} from '@spendly/api-client';
import type { ActivateRecurringExpenseRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new RecurringExpensesApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies ActivateRecurringExpenseRequest;

  try {
    const data = await api.activateRecurringExpense(body);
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
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**RecurringExpense**](RecurringExpense.md)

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


## createRecurringExpense

> RecurringExpense createRecurringExpense(recurringExpenseRequest, profile)

Cria uma despesa fixa no perfil ativo

### Example

```ts
import {
  Configuration,
  RecurringExpensesApi,
} from '@spendly/api-client';
import type { CreateRecurringExpenseRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new RecurringExpensesApi(config);

  const body = {
    // RecurringExpenseRequest
    recurringExpenseRequest: ...,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies CreateRecurringExpenseRequest;

  try {
    const data = await api.createRecurringExpense(body);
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
| **recurringExpenseRequest** | [RecurringExpenseRequest](RecurringExpenseRequest.md) |  | |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**RecurringExpense**](RecurringExpense.md)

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


## deactivateRecurringExpense

> RecurringExpense deactivateRecurringExpense(id, profile)

Desativa a despesa fixa; ela sai da previsão

### Example

```ts
import {
  Configuration,
  RecurringExpensesApi,
} from '@spendly/api-client';
import type { DeactivateRecurringExpenseRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new RecurringExpensesApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies DeactivateRecurringExpenseRequest;

  try {
    const data = await api.deactivateRecurringExpense(body);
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
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**RecurringExpense**](RecurringExpense.md)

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


## getRecurringExpense

> RecurringExpense getRecurringExpense(id, profile)

Devolve uma despesa fixa

### Example

```ts
import {
  Configuration,
  RecurringExpensesApi,
} from '@spendly/api-client';
import type { GetRecurringExpenseRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new RecurringExpensesApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies GetRecurringExpenseRequest;

  try {
    const data = await api.getRecurringExpense(body);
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
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**RecurringExpense**](RecurringExpense.md)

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


## listRecurringExpenses

> Array&lt;RecurringExpense&gt; listRecurringExpenses(profile, includeInactive)

Lista as despesas fixas do perfil ativo, por dia de vencimento

Por padrão só as ativas.

### Example

```ts
import {
  Configuration,
  RecurringExpensesApi,
} from '@spendly/api-client';
import type { ListRecurringExpensesRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new RecurringExpensesApi(config);

  const body = {
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
    // boolean (optional)
    includeInactive: true,
  } satisfies ListRecurringExpensesRequest;

  try {
    const data = await api.listRecurringExpenses(body);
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
| **includeInactive** | `boolean` |  | [Optional] [Defaults to `false`] |

### Return type

[**Array&lt;RecurringExpense&gt;**](RecurringExpense.md)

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


## updateRecurringExpense

> RecurringExpense updateRecurringExpense(id, recurringExpenseRequest, profile)

Altera uma despesa fixa

### Example

```ts
import {
  Configuration,
  RecurringExpensesApi,
} from '@spendly/api-client';
import type { UpdateRecurringExpenseRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new RecurringExpensesApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // RecurringExpenseRequest
    recurringExpenseRequest: ...,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies UpdateRecurringExpenseRequest;

  try {
    const data = await api.updateRecurringExpense(body);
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
| **recurringExpenseRequest** | [RecurringExpenseRequest](RecurringExpenseRequest.md) |  | |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**RecurringExpense**](RecurringExpense.md)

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

