# spendly_api.api.SharedAccountApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createSharedAccount**](SharedAccountApi.md#createsharedaccount) | **POST** /v1/shared-account | Cria a conta compartilhada; quem cria vira administrador
[**getSharedAccount**](SharedAccountApi.md#getsharedaccount) | **GET** /v1/shared-account | Devolve a conta compartilhada do usuário logado


# **createSharedAccount**
> SharedAccount createSharedAccount(sharedAccountRequest)

Cria a conta compartilhada; quem cria vira administrador

Cada usuário participa de no máximo uma conta. Se já participa, responde ALREADY_IN_SHARED_ACCOUNT.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSharedAccountApi();
final SharedAccountRequest sharedAccountRequest = ; // SharedAccountRequest | 

try {
    final response = api.createSharedAccount(sharedAccountRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SharedAccountApi->createSharedAccount: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **sharedAccountRequest** | [**SharedAccountRequest**](SharedAccountRequest.md)|  | 

### Return type

[**SharedAccount**](SharedAccount.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getSharedAccount**
> SharedAccount getSharedAccount()

Devolve a conta compartilhada do usuário logado

Responde NOT_FOUND quando o usuário não participa de nenhuma conta compartilhada.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSharedAccountApi();

try {
    final response = api.getSharedAccount();
    print(response);
} on DioException catch (e) {
    print('Exception when calling SharedAccountApi->getSharedAccount: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SharedAccount**](SharedAccount.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

