# MoodApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**getMood**](MoodApi.md#getmood) | **GET** /v1/mood | Humor financeiro do mascote no mês, com os motivos |



## getMood

> Mood getMood(month, profile)

Humor financeiro do mascote no mês, com os motivos

Calculado só com os dados do perfil pedido: o humor pessoal não considera os registros do casal e o do casal não considera os pessoais. Usa orçamento, plano 50/30/20, receitas (se o controle estiver ligado); os limites vêm em &#x60;criteria&#x60;.

### Example

```ts
import {
  Configuration,
  MoodApi,
} from '@spendly/api-client';
import type { GetMoodRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new MoodApi(config);

  const body = {
    // string
    month: 2026-12,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies GetMoodRequest;

  try {
    const data = await api.getMood(body);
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

[**Mood**](Mood.md)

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

