# spendly_api.api.HistoryApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getMonthDistribution**](HistoryApi.md#getmonthdistribution) | **GET** /v1/history/months/{month}/distribution | Distribuição do mês por forma de pagamento e por categoria
[**listMonthlyHistory**](HistoryApi.md#listmonthlyhistory) | **GET** /v1/history/months | Série mensal de despesas, receitas e saldo para um intervalo de meses


# **getMonthDistribution**
> MonthDistribution getMonthDistribution(month, profile)

Distribuição do mês por forma de pagamento e por categoria

Considera só as parcelas que vencem no mês, do perfil ativo.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getHistoryApi();
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.getMonthDistribution(month, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling HistoryApi->getMonthDistribution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**MonthDistribution**](MonthDistribution.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMonthlyHistory**
> BuiltList<MonthPoint> listMonthlyHistory(from, to, profile)

Série mensal de despesas, receitas e saldo para um intervalo de meses

Um item por mês do intervalo, em ordem cronológica, inclusive meses sem movimento. Despesas são as parcelas que vencem no mês, do perfil ativo; receitas entram pelo mês de referência, só no perfil pessoal e com o controle de receitas ligado. O intervalo tem no máximo 24 meses (INVALID_PERIOD).

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getHistoryApi();
final String from = 2026-12; // String | 
final String to = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.listMonthlyHistory(from, to, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling HistoryApi->listMonthlyHistory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **from** | **String**|  | 
 **to** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**BuiltList&lt;MonthPoint&gt;**](MonthPoint.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

