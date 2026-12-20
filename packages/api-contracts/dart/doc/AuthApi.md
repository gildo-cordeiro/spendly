# spendly_api.api.AuthApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**confirmEmail**](AuthApi.md#confirmemail) | **POST** /v1/auth/email-verification/confirm | Confirma o e-mail com o token recebido
[**confirmPasswordReset**](AuthApi.md#confirmpasswordreset) | **POST** /v1/auth/password-reset/confirm | Troca a senha com o token recebido por e-mail
[**listSessions**](AuthApi.md#listsessions) | **GET** /v1/auth/sessions | Lista as sessões ativas do usuário
[**login**](AuthApi.md#login) | **POST** /v1/auth/login | Entra com e-mail e senha e abre uma sessão para o dispositivo
[**logout**](AuthApi.md#logout) | **POST** /v1/auth/logout | Encerra a sessão do dispositivo dono do refresh token
[**refreshTokens**](AuthApi.md#refreshtokens) | **POST** /v1/auth/refresh | Troca o refresh token por um par novo
[**register**](AuthApi.md#register) | **POST** /v1/auth/register | Cria a conta e envia o e-mail de verificação
[**requestPasswordReset**](AuthApi.md#requestpasswordreset) | **POST** /v1/auth/password-reset/request | Envia por e-mail o link para criar uma nova senha
[**resendVerificationEmail**](AuthApi.md#resendverificationemail) | **POST** /v1/auth/email-verification/resend | Reenvia o e-mail de verificação
[**revokeSession**](AuthApi.md#revokesession) | **DELETE** /v1/auth/sessions/{sessionId} | Encerra uma sessão do usuário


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

# **confirmPasswordReset**
> confirmPasswordReset(confirmPasswordResetRequest)

Troca a senha com o token recebido por e-mail

O token vale uma vez. A troca encerra todas as sessões do usuário.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAuthApi();
final ConfirmPasswordResetRequest confirmPasswordResetRequest = ; // ConfirmPasswordResetRequest | 

try {
    api.confirmPasswordReset(confirmPasswordResetRequest);
} on DioException catch (e) {
    print('Exception when calling AuthApi->confirmPasswordReset: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **confirmPasswordResetRequest** | [**ConfirmPasswordResetRequest**](ConfirmPasswordResetRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listSessions**
> BuiltList<Session> listSessions()

Lista as sessões ativas do usuário

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAuthApi();

try {
    final response = api.listSessions();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->listSessions: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**BuiltList&lt;Session&gt;**](Session.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **login**
> AuthTokens login(loginRequest)

Entra com e-mail e senha e abre uma sessão para o dispositivo

E-mail ou senha errados respondem sempre INVALID_CREDENTIALS, sem dizer qual falhou.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAuthApi();
final LoginRequest loginRequest = ; // LoginRequest | 

try {
    final response = api.login(loginRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->login: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **loginRequest** | [**LoginRequest**](LoginRequest.md)|  | 

### Return type

[**AuthTokens**](AuthTokens.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **logout**
> logout(refreshTokenRequest)

Encerra a sessão do dispositivo dono do refresh token

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAuthApi();
final RefreshTokenRequest refreshTokenRequest = ; // RefreshTokenRequest | 

try {
    api.logout(refreshTokenRequest);
} on DioException catch (e) {
    print('Exception when calling AuthApi->logout: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **refreshTokenRequest** | [**RefreshTokenRequest**](RefreshTokenRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **refreshTokens**
> AuthTokens refreshTokens(refreshTokenRequest)

Troca o refresh token por um par novo

Cada refresh token vale uma vez. Reusar um já trocado encerra a sessão do dispositivo.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAuthApi();
final RefreshTokenRequest refreshTokenRequest = ; // RefreshTokenRequest | 

try {
    final response = api.refreshTokens(refreshTokenRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->refreshTokens: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **refreshTokenRequest** | [**RefreshTokenRequest**](RefreshTokenRequest.md)|  | 

### Return type

[**AuthTokens**](AuthTokens.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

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

# **requestPasswordReset**
> requestPasswordReset(passwordResetRequest)

Envia por e-mail o link para criar uma nova senha

Responde 202 exista ou não a conta, para não revelar quem está cadastrado.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAuthApi();
final PasswordResetRequest passwordResetRequest = ; // PasswordResetRequest | 

try {
    api.requestPasswordReset(passwordResetRequest);
} on DioException catch (e) {
    print('Exception when calling AuthApi->requestPasswordReset: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **passwordResetRequest** | [**PasswordResetRequest**](PasswordResetRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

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

# **revokeSession**
> revokeSession(sessionId)

Encerra uma sessão do usuário

O access token da sessão encerrada continua válido até vencer (no máximo 15 minutos).

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAuthApi();
final String sessionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.revokeSession(sessionId);
} on DioException catch (e) {
    print('Exception when calling AuthApi->revokeSession: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **sessionId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

