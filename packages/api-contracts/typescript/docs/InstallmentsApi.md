# InstallmentsApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**getInstallmentSchedule**](InstallmentsApi.md#getinstallmentschedule) | **GET** /v1/installments/schedule | Parcelas por mês: quanto vence em cada mês e quando cada compra parcelada acaba |



## getInstallmentSchedule

> InstallmentSchedule getInstallmentSchedule(from, months, profile)

Parcelas por mês: quanto vence em cada mês e quando cada compra parcelada acaba

Considera as compras parceladas do perfil ativo que ainda têm parcela pendente a partir do mês inicial; compras já quitadas ficam de fora. Sem &#x60;months&#x60;, vai até o mês da última parcela.

### Example

```ts
import {
  Configuration,
  InstallmentsApi,
} from '@spendly/api-client';
import type { GetInstallmentScheduleRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new InstallmentsApi(config);

  const body = {
    // string | Mês inicial; padrão é o mês atual (optional)
    from: 2026-12,
    // number | Quantidade de meses de 1 a 60; ausente significa até a última parcela (optional)
    months: 56,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies GetInstallmentScheduleRequest;

  try {
    const data = await api.getInstallmentSchedule(body);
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
| **from** | `string` | Mês inicial; padrão é o mês atual | [Optional] [Defaults to `undefined`] |
| **months** | `number` | Quantidade de meses de 1 a 60; ausente significa até a última parcela | [Optional] [Defaults to `undefined`] |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**InstallmentSchedule**](InstallmentSchedule.md)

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

