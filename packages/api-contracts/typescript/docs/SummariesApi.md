# SummariesApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**getMonthlySummary**](SummariesApi.md#getmonthlysummary) | **GET** /v1/summaries/{month} | Resumo do mês: total, pago e pendente, categorias, grupos 50/30/20 e próximas parcelas |



## getMonthlySummary

> MonthlySummary getMonthlySummary(month, profile)

Resumo do mês: total, pago e pendente, categorias, grupos 50/30/20 e próximas parcelas

Considera só as parcelas que vencem no mês, das despesas do perfil ativo (pessoal ou casal). Serve para qualquer mês, passado ou futuro. Receita e orçamento só existem no perfil pessoal por enquanto, e vêm nulos no do casal.

### Example

```ts
import {
  Configuration,
  SummariesApi,
} from '@spendly/api-client';
import type { GetMonthlySummaryRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SummariesApi(config);

  const body = {
    // string
    month: 2026-12,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies GetMonthlySummaryRequest;

  try {
    const data = await api.getMonthlySummary(body);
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
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**MonthlySummary**](MonthlySummary.md)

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

