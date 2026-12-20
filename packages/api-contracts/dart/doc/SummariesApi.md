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
> MonthlySummary getMonthlySummary(month, profile)

Resumo do mês: total, pago e pendente, categorias, grupos 50/30/20 e próximas parcelas

Considera só as parcelas que vencem no mês, das despesas do perfil ativo (pessoal ou casal). Serve para qualquer mês, passado ou futuro. Receita e orçamento só existem no perfil pessoal por enquanto, e vêm nulos no do casal.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSummariesApi();
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.getMonthlySummary(month, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SummariesApi->getMonthlySummary: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**MonthlySummary**](MonthlySummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

