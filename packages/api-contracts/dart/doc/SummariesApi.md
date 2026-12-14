# spendly_api.api.SummariesApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getMonthlySummary**](SummariesApi.md#getmonthlysummary) | **GET** /v1/summaries/{month} | Resumo do mês: total, pago e pendente, categorias, grupos 50/30/20 e próximas parcelas


# **getMonthlySummary**
> MonthlySummary getMonthlySummary(month, scope)

Resumo do mês: total, pago e pendente, categorias, grupos 50/30/20 e próximas parcelas

Considera só as parcelas que vencem no mês, das despesas registradas pelo usuário. Serve para qualquer mês, passado ou futuro. Sem scope, soma pessoais e compartilhadas.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSummariesApi();
final String month = 2026-12; // String | 
final String scope = scope_example; // String | 

try {
    final response = api.getMonthlySummary(month, scope);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SummariesApi->getMonthlySummary: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **scope** | **String**|  | [optional] 

### Return type

[**MonthlySummary**](MonthlySummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

