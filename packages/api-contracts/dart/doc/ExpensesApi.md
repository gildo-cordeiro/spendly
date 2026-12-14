# spendly_api.api.ExpensesApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createExpense**](ExpensesApi.md#createexpense) | **POST** /v1/expenses | Registra uma despesa em nome do usuário logado
[**deleteExpense**](ExpensesApi.md#deleteexpense) | **DELETE** /v1/expenses/{id} | Exclui uma despesa
[**getExpense**](ExpensesApi.md#getexpense) | **GET** /v1/expenses/{id} | Devolve uma despesa
[**listExpenses**](ExpensesApi.md#listexpenses) | **GET** /v1/expenses | Lista as despesas do mês, da mais recente para a mais antiga
[**updateExpense**](ExpensesApi.md#updateexpense) | **PUT** /v1/expenses/{id} | Altera uma despesa


# **createExpense**
> Expense createExpense(expenseRequest)

Registra uma despesa em nome do usuário logado

A categoria precisa ser do usuário e estar ativa (INVALID_CATEGORY).

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getExpensesApi();
final ExpenseRequest expenseRequest = ; // ExpenseRequest | 

try {
    final response = api.createExpense(expenseRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ExpensesApi->createExpense: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **expenseRequest** | [**ExpenseRequest**](ExpenseRequest.md)|  | 

### Return type

[**Expense**](Expense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteExpense**
> deleteExpense(id)

Exclui uma despesa

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getExpensesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.deleteExpense(id);
} on DioException catch (e) {
    print('Exception when calling ExpensesApi->deleteExpense: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getExpense**
> Expense getExpense(id)

Devolve uma despesa

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getExpensesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.getExpense(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ExpensesApi->getExpense: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**Expense**](Expense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listExpenses**
> BuiltList<Expense> listExpenses(month, categoryId, paymentMethod, scope)

Lista as despesas do mês, da mais recente para a mais antiga

Despesas registradas pelo usuário. O mês é o da data da compra.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getExpensesApi();
final String month = 2026-12; // String | 
final String categoryId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String paymentMethod = paymentMethod_example; // String | 
final String scope = scope_example; // String | 

try {
    final response = api.listExpenses(month, categoryId, paymentMethod, scope);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ExpensesApi->listExpenses: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **categoryId** | **String**|  | [optional] 
 **paymentMethod** | **String**|  | [optional] 
 **scope** | **String**|  | [optional] 

### Return type

[**BuiltList&lt;Expense&gt;**](Expense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateExpense**
> Expense updateExpense(id, expenseRequest)

Altera uma despesa

Pode manter uma categoria que foi arquivada depois, mas não trocar por outra arquivada.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getExpensesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ExpenseRequest expenseRequest = ; // ExpenseRequest | 

try {
    final response = api.updateExpense(id, expenseRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ExpensesApi->updateExpense: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **expenseRequest** | [**ExpenseRequest**](ExpenseRequest.md)|  | 

### Return type

[**Expense**](Expense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

