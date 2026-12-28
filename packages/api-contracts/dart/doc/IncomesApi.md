# spendly_api.api.IncomesApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createIncome**](IncomesApi.md#createincome) | **POST** /v1/incomes | Registra uma receita do usuário logado
[**deleteIncome**](IncomesApi.md#deleteincome) | **DELETE** /v1/incomes/{id} | Exclui uma receita
[**getIncome**](IncomesApi.md#getincome) | **GET** /v1/incomes/{id} | Devolve uma receita
[**listIncomes**](IncomesApi.md#listincomes) | **GET** /v1/incomes | Lista as receitas do mês de referência, da mais recente para a mais antiga
[**markIncomeReceived**](IncomesApi.md#markincomereceived) | **POST** /v1/incomes/{id}/received | Marca como já recebida uma receita com data futura, para o saldo da conta contá-la hoje
[**updateIncome**](IncomesApi.md#updateincome) | **PUT** /v1/incomes/{id} | Altera uma receita


# **createIncome**
> Income createIncome(incomeRequest, profile)

Registra uma receita do usuário logado

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getIncomesApi();
final IncomeRequest incomeRequest = ; // IncomeRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.createIncome(incomeRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling IncomesApi->createIncome: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **incomeRequest** | [**IncomeRequest**](IncomeRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Income**](Income.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteIncome**
> deleteIncome(id, profile)

Exclui uma receita

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getIncomesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    api.deleteIncome(id, profile);
} on DioException catch (e) {
    print('Exception when calling IncomesApi->deleteIncome: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getIncome**
> Income getIncome(id, profile)

Devolve uma receita

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getIncomesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.getIncome(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling IncomesApi->getIncome: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Income**](Income.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listIncomes**
> BuiltList<Income> listIncomes(month, profile)

Lista as receitas do mês de referência, da mais recente para a mais antiga

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getIncomesApi();
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.listIncomes(month, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling IncomesApi->listIncomes: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**BuiltList&lt;Income&gt;**](Income.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **markIncomeReceived**
> Income markIncomeReceived(id, profile)

Marca como já recebida uma receita com data futura, para o saldo da conta contá-la hoje

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getIncomesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.markIncomeReceived(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling IncomesApi->markIncomeReceived: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Income**](Income.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateIncome**
> Income updateIncome(id, incomeRequest, profile)

Altera uma receita

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getIncomesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final IncomeRequest incomeRequest = ; // IncomeRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.updateIncome(id, incomeRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling IncomesApi->updateIncome: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **incomeRequest** | [**IncomeRequest**](IncomeRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Income**](Income.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

