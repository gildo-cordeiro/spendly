# spendly_api.api.RecurringExpensesApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**activateRecurringExpense**](RecurringExpensesApi.md#activaterecurringexpense) | **POST** /v1/recurring-expenses/{id}/activate | Reativa uma despesa fixa desativada
[**createRecurringExpense**](RecurringExpensesApi.md#createrecurringexpense) | **POST** /v1/recurring-expenses | Cria uma despesa fixa no perfil ativo
[**deactivateRecurringExpense**](RecurringExpensesApi.md#deactivaterecurringexpense) | **POST** /v1/recurring-expenses/{id}/deactivate | Desativa a despesa fixa; ela sai da previsão
[**getRecurringExpense**](RecurringExpensesApi.md#getrecurringexpense) | **GET** /v1/recurring-expenses/{id} | Devolve uma despesa fixa
[**listRecurringExpenses**](RecurringExpensesApi.md#listrecurringexpenses) | **GET** /v1/recurring-expenses | Lista as despesas fixas do perfil ativo, por dia de vencimento
[**updateRecurringExpense**](RecurringExpensesApi.md#updaterecurringexpense) | **PUT** /v1/recurring-expenses/{id} | Altera uma despesa fixa


# **activateRecurringExpense**
> RecurringExpense activateRecurringExpense(id, profile)

Reativa uma despesa fixa desativada

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getRecurringExpensesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.activateRecurringExpense(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RecurringExpensesApi->activateRecurringExpense: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**RecurringExpense**](RecurringExpense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createRecurringExpense**
> RecurringExpense createRecurringExpense(recurringExpenseRequest, profile)

Cria uma despesa fixa no perfil ativo

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getRecurringExpensesApi();
final RecurringExpenseRequest recurringExpenseRequest = ; // RecurringExpenseRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.createRecurringExpense(recurringExpenseRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RecurringExpensesApi->createRecurringExpense: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **recurringExpenseRequest** | [**RecurringExpenseRequest**](RecurringExpenseRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**RecurringExpense**](RecurringExpense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deactivateRecurringExpense**
> RecurringExpense deactivateRecurringExpense(id, profile)

Desativa a despesa fixa; ela sai da previsão

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getRecurringExpensesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.deactivateRecurringExpense(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RecurringExpensesApi->deactivateRecurringExpense: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**RecurringExpense**](RecurringExpense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getRecurringExpense**
> RecurringExpense getRecurringExpense(id, profile)

Devolve uma despesa fixa

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getRecurringExpensesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.getRecurringExpense(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RecurringExpensesApi->getRecurringExpense: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**RecurringExpense**](RecurringExpense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listRecurringExpenses**
> BuiltList<RecurringExpense> listRecurringExpenses(profile, includeInactive)

Lista as despesas fixas do perfil ativo, por dia de vencimento

Por padrão só as ativas.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getRecurringExpensesApi();
final String profile = profile_example; // String | 
final bool includeInactive = true; // bool | 

try {
    final response = api.listRecurringExpenses(profile, includeInactive);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RecurringExpensesApi->listRecurringExpenses: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **profile** | **String**|  | [optional] [default to 'PERSONAL']
 **includeInactive** | **bool**|  | [optional] [default to false]

### Return type

[**BuiltList&lt;RecurringExpense&gt;**](RecurringExpense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateRecurringExpense**
> RecurringExpense updateRecurringExpense(id, recurringExpenseRequest, profile)

Altera uma despesa fixa

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getRecurringExpensesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final RecurringExpenseRequest recurringExpenseRequest = ; // RecurringExpenseRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.updateRecurringExpense(id, recurringExpenseRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RecurringExpensesApi->updateRecurringExpense: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **recurringExpenseRequest** | [**RecurringExpenseRequest**](RecurringExpenseRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**RecurringExpense**](RecurringExpense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

