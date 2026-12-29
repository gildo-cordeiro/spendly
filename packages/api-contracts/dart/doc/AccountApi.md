# spendly_api.api.AccountApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**changePassword**](AccountApi.md#changepassword) | **PUT** /v1/account/password | Troca a senha do usuário logado
[**getAccount**](AccountApi.md#getaccount) | **GET** /v1/account | Devolve o usuário logado
[**getCoupleAlerts**](AccountApi.md#getcouplealerts) | **GET** /v1/account/couple-alerts | Devolve as preferências dos avisos do casal
[**getPreferences**](AccountApi.md#getpreferences) | **GET** /v1/account/preferences | Devolve as preferências do usuário logado
[**registerDevice**](AccountApi.md#registerdevice) | **PUT** /v1/account/devices | Registra o aparelho para receber avisos do casal
[**unregisterDevice**](AccountApi.md#unregisterdevice) | **DELETE** /v1/account/devices | Remove o aparelho dos avisos do casal
[**updateAccount**](AccountApi.md#updateaccount) | **PATCH** /v1/account | Edita o nome do usuário logado
[**updateCoupleAlerts**](AccountApi.md#updatecouplealerts) | **PUT** /v1/account/couple-alerts | Altera as preferências dos avisos do casal
[**updatePreferences**](AccountApi.md#updatepreferences) | **PUT** /v1/account/preferences | Altera as preferências do usuário logado


# **changePassword**
> changePassword(changePasswordRequest)

Troca a senha do usuário logado

Exige a senha atual. Encerra as sessões dos outros aparelhos; a deste continua.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAccountApi();
final ChangePasswordRequest changePasswordRequest = ; // ChangePasswordRequest | 

try {
    api.changePassword(changePasswordRequest);
} on DioException catch (e) {
    print('Exception when calling AccountApi->changePassword: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **changePasswordRequest** | [**ChangePasswordRequest**](ChangePasswordRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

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

# **getCoupleAlerts**
> CoupleAlerts getCoupleAlerts()

Devolve as preferências dos avisos do casal

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAccountApi();

try {
    final response = api.getCoupleAlerts();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AccountApi->getCoupleAlerts: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**CoupleAlerts**](CoupleAlerts.md)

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

# **registerDevice**
> registerDevice(deviceTokenRequest)

Registra o aparelho para receber avisos do casal

Um token pertence a um só usuário: registrar de novo troca o dono.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAccountApi();
final DeviceTokenRequest deviceTokenRequest = ; // DeviceTokenRequest | 

try {
    api.registerDevice(deviceTokenRequest);
} on DioException catch (e) {
    print('Exception when calling AccountApi->registerDevice: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **deviceTokenRequest** | [**DeviceTokenRequest**](DeviceTokenRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **unregisterDevice**
> unregisterDevice(deviceTokenRequest)

Remove o aparelho dos avisos do casal

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAccountApi();
final DeviceTokenRequest deviceTokenRequest = ; // DeviceTokenRequest | 

try {
    api.unregisterDevice(deviceTokenRequest);
} on DioException catch (e) {
    print('Exception when calling AccountApi->unregisterDevice: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **deviceTokenRequest** | [**DeviceTokenRequest**](DeviceTokenRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateAccount**
> User updateAccount(updateAccountRequest)

Edita o nome do usuário logado

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAccountApi();
final UpdateAccountRequest updateAccountRequest = ; // UpdateAccountRequest | 

try {
    final response = api.updateAccount(updateAccountRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AccountApi->updateAccount: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **updateAccountRequest** | [**UpdateAccountRequest**](UpdateAccountRequest.md)|  | 

### Return type

[**User**](User.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateCoupleAlerts**
> CoupleAlerts updateCoupleAlerts(coupleAlertsRequest)

Altera as preferências dos avisos do casal

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAccountApi();
final CoupleAlertsRequest coupleAlertsRequest = ; // CoupleAlertsRequest | 

try {
    final response = api.updateCoupleAlerts(coupleAlertsRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AccountApi->updateCoupleAlerts: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **coupleAlertsRequest** | [**CoupleAlertsRequest**](CoupleAlertsRequest.md)|  | 

### Return type

[**CoupleAlerts**](CoupleAlerts.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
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

