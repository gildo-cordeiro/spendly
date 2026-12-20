# spendly_api.api.MoodApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getMood**](MoodApi.md#getmood) | **GET** /v1/mood | Humor financeiro do mascote no mês, com os motivos


# **getMood**
> Mood getMood(month, profile)

Humor financeiro do mascote no mês, com os motivos

Calculado só com os dados do perfil pedido: o humor pessoal não considera os registros do casal e o do casal não considera os pessoais. Usa orçamento, plano 50/30/20, receitas (se o controle estiver ligado); os limites vêm em `criteria`.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getMoodApi();
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.getMood(month, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MoodApi->getMood: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Mood**](Mood.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

