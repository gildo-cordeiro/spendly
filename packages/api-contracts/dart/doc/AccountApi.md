# spendly_api.api.AccountApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getAccount**](AccountApi.md#getaccount) | **GET** /v1/account | Devolve o usuário logado
[**getPreferences**](AccountApi.md#getpreferences) | **GET** /v1/account/preferences | Devolve as preferências do usuário logado
[**updatePreferences**](AccountApi.md#updatepreferences) | **PUT** /v1/account/preferences | Altera as preferências do usuário logado


# **getAccount**
> User getAccount()

Devolve o usuário logado

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAccountApi();

try {
    final response = api.getAccount();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AccountApi->getAccount: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**User**](User.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getPreferences**
> Preferences getPreferences()

Devolve as preferências do usuário logado

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAccountApi();

try {
    final response = api.getPreferences();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AccountApi->getPreferences: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**Preferences**](Preferences.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updatePreferences**
> Preferences updatePreferences(preferencesRequest)

Altera as preferências do usuário logado

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAccountApi();
final PreferencesRequest preferencesRequest = ; // PreferencesRequest | 

try {
    final response = api.updatePreferences(preferencesRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AccountApi->updatePreferences: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **preferencesRequest** | [**PreferencesRequest**](PreferencesRequest.md)|  | 

### Return type

[**Preferences**](Preferences.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

