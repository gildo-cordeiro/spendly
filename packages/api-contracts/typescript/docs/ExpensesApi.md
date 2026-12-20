# ExpensesApi

All URIs are relative to *http://localhost*

| Method | HTTP request | Description |
|------------- | ------------- | -------------|
| [**createExpense**](ExpensesApi.md#createexpense) | **POST** /v1/expenses | Registra uma despesa em nome do usuário logado |
| [**deleteExpense**](ExpensesApi.md#deleteexpense) | **DELETE** /v1/expenses/{id} | Exclui uma despesa e suas parcelas |
| [**getExpense**](ExpensesApi.md#getexpense) | **GET** /v1/expenses/{id} | Devolve uma despesa |
| [**listDailyExpenses**](ExpensesApi.md#listdailyexpenses) | **GET** /v1/expenses/daily | Lista as tarefas do dia: parcelas que vencem na data e despesas registradas nela |
| [**listExpenses**](ExpensesApi.md#listexpenses) | **GET** /v1/expenses | Lista as despesas com parcela vencendo no mês, da compra mais recente para a mais antiga |
| [**payInstallment**](ExpensesApi.md#payinstallment) | **POST** /v1/expenses/{id}/installments/{number}/pay | Marca a parcela como paga |
| [**unpayInstallment**](ExpensesApi.md#unpayinstallment) | **POST** /v1/expenses/{id}/installments/{number}/unpay | Volta a parcela para pendente |
| [**updateExpense**](ExpensesApi.md#updateexpense) | **PUT** /v1/expenses/{id} | Altera uma despesa |



## createExpense

> Expense createExpense(expenseRequest)

Registra uma despesa em nome do usuário logado

A categoria precisa ser do usuário e estar ativa (INVALID_CATEGORY). As parcelas são geradas na mesma operação.

### Example

```ts
import {
  Configuration,
  ExpensesApi,
} from '@spendly/api-client';
import type { CreateExpenseRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new ExpensesApi(config);

  const body = {
    // ExpenseRequest
    expenseRequest: ...,
  } satisfies CreateExpenseRequest;

  try {
    const data = await api.createExpense(body);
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
| **expenseRequest** | [ExpenseRequest](ExpenseRequest.md) |  | |

### Return type

[**Expense**](Expense.md)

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


## deleteExpense

> deleteExpense(id)

Exclui uma despesa e suas parcelas

Com parcela paga, responde EXPENSE_HAS_PAID_INSTALLMENTS para não perder o histórico.

### Example

```ts
import {
  Configuration,
  ExpensesApi,
} from '@spendly/api-client';
import type { DeleteExpenseRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new ExpensesApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
  } satisfies DeleteExpenseRequest;

  try {
    const data = await api.deleteExpense(body);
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


## getExpense

> Expense getExpense(id)

Devolve uma despesa

### Example

```ts
import {
  Configuration,
  ExpensesApi,
} from '@spendly/api-client';
import type { GetExpenseRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new ExpensesApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
  } satisfies GetExpenseRequest;

  try {
    const data = await api.getExpense(body);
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

[**Expense**](Expense.md)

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


## listDailyExpenses

> Array&lt;MonthlyExpense&gt; listDailyExpenses(date)

Lista as tarefas do dia: parcelas que vencem na data e despesas registradas nela

Registro no dia é contado no fuso America/Fortaleza. Despesa registrada no dia sem parcela vencendo nele vem com a 1ª parcela. Da compra mais recente para a mais antiga.

### Example

```ts
import {
  Configuration,
  ExpensesApi,
} from '@spendly/api-client';
import type { ListDailyExpensesRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new ExpensesApi(config);

  const body = {
    // Date
    date: 2013-10-20,
  } satisfies ListDailyExpensesRequest;

  try {
    const data = await api.listDailyExpenses(body);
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
| **date** | `Date` |  | [Defaults to `undefined`] |

### Return type

[**Array&lt;MonthlyExpense&gt;**](MonthlyExpense.md)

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


## listExpenses

> Array&lt;MonthlyExpense&gt; listExpenses(month, categoryId, paymentMethod, scope)

Lista as despesas com parcela vencendo no mês, da compra mais recente para a mais antiga

Despesas registradas pelo usuário. Cada item traz a parcela do mês; compra à vista entra no mês da compra.

### Example

```ts
import {
  Configuration,
  ExpensesApi,
} from '@spendly/api-client';
import type { ListExpensesRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new ExpensesApi(config);

  const body = {
    // string
    month: 2026-12,
    // string (optional)
    categoryId: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // 'CREDIT' | 'DEBIT' | 'PIX' | 'CASH' | 'OTHER' (optional)
    paymentMethod: paymentMethod_example,
    // 'PERSONAL' | 'SHARED' (optional)
    scope: scope_example,
  } satisfies ListExpensesRequest;

  try {
    const data = await api.listExpenses(body);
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
| **categoryId** | `string` |  | [Optional] [Defaults to `undefined`] |
| **paymentMethod** | `CREDIT`, `DEBIT`, `PIX`, `CASH`, `OTHER` |  | [Optional] [Defaults to `undefined`] [Enum: CREDIT, DEBIT, PIX, CASH, OTHER] |
| **scope** | `PERSONAL`, `SHARED` |  | [Optional] [Defaults to `undefined`] [Enum: PERSONAL, SHARED] |

### Return type

[**Array&lt;MonthlyExpense&gt;**](MonthlyExpense.md)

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


## payInstallment

> Expense payInstallment(id, number)

Marca a parcela como paga

### Example

```ts
import {
  Configuration,
  ExpensesApi,
} from '@spendly/api-client';
import type { PayInstallmentRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new ExpensesApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // number
    number: 56,
  } satisfies PayInstallmentRequest;

  try {
    const data = await api.payInstallment(body);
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
| **number** | `number` |  | [Defaults to `undefined`] |

### Return type

[**Expense**](Expense.md)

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


## unpayInstallment

> Expense unpayInstallment(id, number)

Volta a parcela para pendente

### Example

```ts
import {
  Configuration,
  ExpensesApi,
} from '@spendly/api-client';
import type { UnpayInstallmentRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new ExpensesApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // number
    number: 56,
  } satisfies UnpayInstallmentRequest;

  try {
    const data = await api.unpayInstallment(body);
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
| **number** | `number` |  | [Defaults to `undefined`] |

### Return type

[**Expense**](Expense.md)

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


## updateExpense

> Expense updateExpense(id, expenseRequest)

Altera uma despesa

Pode manter uma categoria que foi arquivada depois, mas não trocar por outra arquivada. Mudar valor, data ou nº de parcelas refaz as parcelas e responde EXPENSE_HAS_PAID_INSTALLMENTS se alguma já estiver paga.

### Example

```ts
import {
  Configuration,
  ExpensesApi,
} from '@spendly/api-client';
import type { UpdateExpenseRequest } from '@spendly/api-client';

async function example() {
  console.log("🚀 Testing @spendly/api-client SDK...");
  const config = new Configuration({ 
    // Configure HTTP bearer authorization: bearerAuth
    accessToken: "YOUR BEARER TOKEN",
  });
  const api = new ExpensesApi(config);

  const body = {
    // string
    id: 38400000-8cf0-11bd-b23e-10b96e4ef00d,
    // ExpenseRequest
    expenseRequest: ...,
  } satisfies UpdateExpenseRequest;

  try {
    const data = await api.updateExpense(body);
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
| **expenseRequest** | [ExpenseRequest](ExpenseRequest.md) |  | |

### Return type

[**Expense**](Expense.md)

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

