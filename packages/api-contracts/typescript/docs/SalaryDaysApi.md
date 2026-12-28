# SalaryDaysApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**getSalaryDays**](SalaryDaysApi.md#getsalarydays) | **GET** /v1/salary-days | Dias do mês em que o salário cai, com sugestões das receitas fixas |
| [**setSalaryDays**](SalaryDaysApi.md#setsalarydaysoperation) | **PUT** /v1/salary-days | Define os dias do mês em que o salário cai |



## getSalaryDays

> SalaryDays getSalaryDays(profile)

Dias do mês em que o salário cai, com sugestões das receitas fixas

### Example

```ts
import {
  Configuration,
  SalaryDaysApi,
} from '@spendly/api-client';
import type { GetSalaryDaysRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SalaryDaysApi(config);

  const body = {
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies GetSalaryDaysRequest;

  try {
    const data = await api.getSalaryDays(body);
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

[**SalaryDays**](SalaryDays.md)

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


## setSalaryDays

> SalaryDays setSalaryDays(setSalaryDaysRequest, profile)

Define os dias do mês em que o salário cai

### Example

```ts
import {
  Configuration,
  SalaryDaysApi,
} from '@spendly/api-client';
import type { SetSalaryDaysOperationRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new SalaryDaysApi(config);

  const body = {
    // SetSalaryDaysRequest
    setSalaryDaysRequest: ...,
    // 'PERSONAL' | 'COUPLE' (optional)
    profile: profile_example,
  } satisfies SetSalaryDaysOperationRequest;

  try {
    const data = await api.setSalaryDays(body);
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
| **setSalaryDaysRequest** | [SetSalaryDaysRequest](SetSalaryDaysRequest.md) |  | |
| **profile** | `PERSONAL`, `COUPLE` |  | [Optional] [Defaults to `&#39;PERSONAL&#39;`] [Enum: PERSONAL, COUPLE] |

### Return type

[**SalaryDays**](SalaryDays.md)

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

