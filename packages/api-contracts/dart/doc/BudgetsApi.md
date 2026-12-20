# spendly_api.api.BudgetsApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**deleteBudget**](BudgetsApi.md#deletebudget) | **DELETE** /v1/budgets/{month} | Remove o orçamento do mês
[**getBudget**](BudgetsApi.md#getbudget) | **GET** /v1/budgets/{month} | Devolve o orçamento configurado para o mês
[**repeatPreviousBudget**](BudgetsApi.md#repeatpreviousbudget) | **POST** /v1/budgets/{month}/repeat-previous | Repete no mês o valor do orçamento mais recente anterior a ele
[**setBudget**](BudgetsApi.md#setbudget) | **PUT** /v1/budgets/{month} | Define ou altera o orçamento do mês


# **deleteBudget**
> deleteBudget(month, profile)

Remove o orçamento do mês

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getBudgetsApi();
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    api.deleteBudget(month, profile);
} on DioException catch (e) {
    print('Exception when calling BudgetsApi->deleteBudget: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getBudget**
> Budget getBudget(month, profile)

Devolve o orçamento configurado para o mês

Responde NOT_FOUND quando o mês não tem orçamento.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getBudgetsApi();
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.getBudget(month, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BudgetsApi->getBudget: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Budget**](Budget.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **repeatPreviousBudget**
> Budget repeatPreviousBudget(month, profile)

Repete no mês o valor do orçamento mais recente anterior a ele

Substitui o orçamento do mês, se houver. Sem orçamento anterior, responde NO_PREVIOUS_BUDGET.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getBudgetsApi();
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.repeatPreviousBudget(month, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BudgetsApi->repeatPreviousBudget: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Budget**](Budget.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setBudget**
> Budget setBudget(month, budgetRequest, profile)

Define ou altera o orçamento do mês

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getBudgetsApi();
final String month = 2026-12; // String | 
final BudgetRequest budgetRequest = ; // BudgetRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.setBudget(month, budgetRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BudgetsApi->setBudget: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **budgetRequest** | [**BudgetRequest**](BudgetRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Budget**](Budget.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

