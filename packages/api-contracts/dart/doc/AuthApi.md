# spendly_api.api.AuthApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**confirmEmail**](AuthApi.md#confirmemail) | **POST** /v1/auth/email-verification/confirm | Confirma o e-mail com o token recebido
[**register**](AuthApi.md#register) | **POST** /v1/auth/register | Cria a conta e envia o e-mail de verificação
[**resendVerificationEmail**](AuthApi.md#resendverificationemail) | **POST** /v1/auth/email-verification/resend | Reenvia o e-mail de verificação


# **confirmEmail**
> confirmEmail(confirmEmailRequest)

Confirma o e-mail com o token recebido

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAuthApi();
final ConfirmEmailRequest confirmEmailRequest = ; // ConfirmEmailRequest | 

try {
    api.confirmEmail(confirmEmailRequest);
} on DioException catch (e) {
    print('Exception when calling AuthApi->confirmEmail: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **confirmEmailRequest** | [**ConfirmEmailRequest**](ConfirmEmailRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **register**
> User register(registerRequest)

Cria a conta e envia o e-mail de verificação

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAuthApi();
final RegisterRequest registerRequest = ; // RegisterRequest | 

try {
    final response = api.register(registerRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->register: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **registerRequest** | [**RegisterRequest**](RegisterRequest.md)|  | 

### Return type

[**User**](User.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resendVerificationEmail**
> resendVerificationEmail(resendVerificationRequest)

Reenvia o e-mail de verificação

Responde 202 exista ou não a conta, para não revelar quem está cadastrado.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAuthApi();
final ResendVerificationRequest resendVerificationRequest = ; // ResendVerificationRequest | 

try {
    api.resendVerificationEmail(resendVerificationRequest);
} on DioException catch (e) {
    print('Exception when calling AuthApi->resendVerificationEmail: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **resendVerificationRequest** | [**ResendVerificationRequest**](ResendVerificationRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

