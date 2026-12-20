# PlansApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**deleteMonthlyPlan**](PlansApi.md#deletemonthlyplan) | **DELETE** /v1/plans/{month} | Remove o planejamento do mês |
| [**getMonthlyPlan**](PlansApi.md#getmonthlyplan) | **GET** /v1/plans/{month} | Planejamento 50/30/20 do mês com os indicadores por grupo |
| [**repeatPreviousPlan**](PlansApi.md#repeatpreviousplan) | **POST** /v1/plans/{month}/repeat-previous | Repete no mês a renda e os percentuais do planejamento mais recente anterior a ele |
| [**setMonthlyPlan**](PlansApi.md#setmonthlyplan) | **PUT** /v1/plans/{month} | Define a renda e os percentuais do mês |



## deleteMonthlyPlan

> deleteMonthlyPlan(month)

Remove o planejamento do mês

### Example

```ts
import {
  Configuration,
  PlansApi,
} from '@spendly/api-client';
import type { DeleteMonthlyPlanRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new PlansApi(config);

  const body = {
    // string
    month: 2026-12,
  } satisfies DeleteMonthlyPlanRequest;

  try {
    const data = await api.deleteMonthlyPlan(body);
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


## getMonthlyPlan

> MonthlyPlan getMonthlyPlan(month)

Planejamento 50/30/20 do mês com os indicadores por grupo

Usa a renda e os percentuais guardados para o mês e só as parcelas que vencem nele. Responde NOT_FOUND quando o mês não tem planejamento.

### Example

```ts
import {
  Configuration,
  PlansApi,
} from '@spendly/api-client';
import type { GetMonthlyPlanRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new PlansApi(config);

  const body = {
    // string
    month: 2026-12,
  } satisfies GetMonthlyPlanRequest;

  try {
    const data = await api.getMonthlyPlan(body);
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

[**MonthlyPlan**](MonthlyPlan.md)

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


## repeatPreviousPlan

> MonthlyPlan repeatPreviousPlan(month)

Repete no mês a renda e os percentuais do planejamento mais recente anterior a ele

Sem planejamento anterior, responde NO_PREVIOUS_PLAN.

### Example

```ts
import {
  Configuration,
  PlansApi,
} from '@spendly/api-client';
import type { RepeatPreviousPlanRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new PlansApi(config);

  const body = {
    // string
    month: 2026-12,
  } satisfies RepeatPreviousPlanRequest;

  try {
    const data = await api.repeatPreviousPlan(body);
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

[**MonthlyPlan**](MonthlyPlan.md)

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


## setMonthlyPlan

> MonthlyPlan setMonthlyPlan(month, planRequest)

Define a renda e os percentuais do mês

Sem percentuais, vale 50/30/20. Os três juntos precisam somar 100% (INVALID_PERCENTAGES). Cada mês guarda a própria configuração, então mudar um mês não altera os anteriores.

### Example

```ts
import {
  Configuration,
  PlansApi,
} from '@spendly/api-client';
import type { SetMonthlyPlanRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new PlansApi(config);

  const body = {
    // string
    month: 2026-12,
    // PlanRequest
    planRequest: ...,
  } satisfies SetMonthlyPlanRequest;

  try {
    const data = await api.setMonthlyPlan(body);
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
| **planRequest** | [PlanRequest](PlanRequest.md) |  | |

### Return type

[**MonthlyPlan**](MonthlyPlan.md)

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

