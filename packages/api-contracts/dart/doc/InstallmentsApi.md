# spendly_api.api.InstallmentsApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getInstallmentSchedule**](InstallmentsApi.md#getinstallmentschedule) | **GET** /v1/installments/schedule | Parcelas por mês: quanto vence em cada mês e quando cada compra parcelada acaba


# **getInstallmentSchedule**
> InstallmentSchedule getInstallmentSchedule(from, months, profile)

Parcelas por mês: quanto vence em cada mês e quando cada compra parcelada acaba

Considera as compras parceladas do perfil ativo que ainda têm parcela pendente a partir do mês inicial; compras já quitadas ficam de fora. Sem `months`, vai até o mês da última parcela.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getInstallmentsApi();
final String from = 2026-12; // String | Mês inicial; padrão é o mês atual
final int months = 56; // int | Quantidade de meses de 1 a 60; ausente significa até a última parcela
final String profile = profile_example; // String | 

try {
    final response = api.getInstallmentSchedule(from, months, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling InstallmentsApi->getInstallmentSchedule: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **from** | **String**| Mês inicial; padrão é o mês atual | [optional] 
 **months** | **int**| Quantidade de meses de 1 a 60; ausente significa até a última parcela | [optional] 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**InstallmentSchedule**](InstallmentSchedule.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

