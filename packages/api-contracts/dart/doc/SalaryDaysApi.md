# spendly_api.api.SalaryDaysApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getSalaryDays**](SalaryDaysApi.md#getsalarydays) | **GET** /v1/salary-days | Dias do mês em que o salário cai, com sugestões das receitas fixas
[**setSalaryDays**](SalaryDaysApi.md#setsalarydays) | **PUT** /v1/salary-days | Define os dias do mês em que o salário cai


# **getSalaryDays**
> SalaryDays getSalaryDays(profile)

Dias do mês em que o salário cai, com sugestões das receitas fixas

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSalaryDaysApi();
final String profile = profile_example; // String | 

try {
    final response = api.getSalaryDays(profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SalaryDaysApi->getSalaryDays: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**SalaryDays**](SalaryDays.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setSalaryDays**
> SalaryDays setSalaryDays(setSalaryDaysRequest, profile)

Define os dias do mês em que o salário cai

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSalaryDaysApi();
final SetSalaryDaysRequest setSalaryDaysRequest = ; // SetSalaryDaysRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.setSalaryDays(setSalaryDaysRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SalaryDaysApi->setSalaryDays: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **setSalaryDaysRequest** | [**SetSalaryDaysRequest**](SetSalaryDaysRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**SalaryDays**](SalaryDays.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

