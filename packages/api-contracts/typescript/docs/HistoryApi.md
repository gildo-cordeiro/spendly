# HistoryApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**getMonthDistribution**](HistoryApi.md#getmonthdistribution) | **GET** /v1/history/months/{month}/distribution | Distribuição do mês por forma de pagamento e por categoria |
| [**listMonthlyHistory**](HistoryApi.md#listmonthlyhistory) | **GET** /v1/history/months | Série mensal de despesas, receitas e saldo para um intervalo de meses |



## getMonthDistribution

> MonthDistribution getMonthDistribution(month, scope)

Distribuição do mês por forma de pagamento e por categoria

Considera só as parcelas que vencem no mês. Sem scope, soma pessoais e compartilhadas.

### Example

```ts
import {
  Configuration,
  HistoryApi,
} from '@spendly/api-client';
import type { GetMonthDistributionRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new HistoryApi(config);

  const body = {
    // string
    month: 2026-12,
    // 'PERSONAL' | 'SHARED' (optional)
    scope: scope_example,
  } satisfies GetMonthDistributionRequest;

  try {
    const data = await api.getMonthDistribution(body);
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
| **scope** | `PERSONAL`, `SHARED` |  | [Optional] [Defaults to `undefined`] [Enum: PERSONAL, SHARED] |

### Return type

[**MonthDistribution**](MonthDistribution.md)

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


## listMonthlyHistory

> Array&lt;MonthPoint&gt; listMonthlyHistory(from, to)

Série mensal de despesas, receitas e saldo para um intervalo de meses

Um item por mês do intervalo, em ordem cronológica, inclusive meses sem movimento. Despesas são as parcelas que vencem no mês (pessoais e compartilhadas); receitas entram pelo mês de referência e só aparecem com o controle de receitas ligado. O intervalo tem no máximo 24 meses (INVALID_PERIOD).

### Example

```ts
import {
  Configuration,
  HistoryApi,
} from '@spendly/api-client';
import type { ListMonthlyHistoryRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new HistoryApi(config);

  const body = {
    // string
    from: 2026-12,
    // string
    to: 2026-12,
  } satisfies ListMonthlyHistoryRequest;

  try {
    const data = await api.listMonthlyHistory(body);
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
| **from** | `string` |  | [Defaults to `undefined`] |
| **to** | `string` |  | [Defaults to `undefined`] |

### Return type

[**Array&lt;MonthPoint&gt;**](MonthPoint.md)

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

