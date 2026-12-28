# spendly_api.api.AccountBalanceApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getAccountBalance**](AccountBalanceApi.md#getaccountbalance) | **GET** /v1/account-balance | Diz se o ponto de partida do saldo da conta já foi informado
[**startAccountBalance**](AccountBalanceApi.md#startaccountbalance) | **PUT** /v1/account-balance | Informa o saldo da conta hoje, o ponto de partida; daí em diante o saldo é calculado pelos lançamentos


# **getAccountBalance**
> AccountBalance getAccountBalance(profile)

Diz se o ponto de partida do saldo da conta já foi informado

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAccountBalanceApi();
final String profile = profile_example; // String | 

try {
    final response = api.getAccountBalance(profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AccountBalanceApi->getAccountBalance: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**AccountBalance**](AccountBalance.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **startAccountBalance**
> AccountBalance startAccountBalance(startAccountBalanceRequest, profile)

Informa o saldo da conta hoje, o ponto de partida; daí em diante o saldo é calculado pelos lançamentos

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAccountBalanceApi();
final StartAccountBalanceRequest startAccountBalanceRequest = ; // StartAccountBalanceRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.startAccountBalance(startAccountBalanceRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AccountBalanceApi->startAccountBalance: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **startAccountBalanceRequest** | [**StartAccountBalanceRequest**](StartAccountBalanceRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**AccountBalance**](AccountBalance.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

