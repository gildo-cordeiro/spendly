# spendly_api.api.AuthWebApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**webLogin**](AuthWebApi.md#weblogin) | **POST** /v1/auth/web/login | Login da web: devolve o access token e grava o refresh token no cookie spendly_refresh
[**webLogout**](AuthWebApi.md#weblogout) | **POST** /v1/auth/web/logout | Encerra a sessão do cookie spendly_refresh e apaga o cookie
[**webRefresh**](AuthWebApi.md#webrefresh) | **POST** /v1/auth/web/refresh | Troca o refresh token do cookie spendly_refresh por um access token novo e um cookie novo


# **webLogin**
> WebAuthTokens webLogin(loginRequest)

Login da web: devolve o access token e grava o refresh token no cookie spendly_refresh

E-mail ou senha errados respondem sempre INVALID_CREDENTIALS, sem dizer qual falhou. Um cookie de sessão anterior neste navegador tem a sessão encerrada.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAuthWebApi();
final LoginRequest loginRequest = ; // LoginRequest | 

try {
    final response = api.webLogin(loginRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthWebApi->webLogin: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **loginRequest** | [**LoginRequest**](LoginRequest.md)|  | 

### Return type

[**WebAuthTokens**](WebAuthTokens.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **webLogout**
> webLogout()

Encerra a sessão do cookie spendly_refresh e apaga o cookie

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAuthWebApi();

try {
    api.webLogout();
} on DioException catch (e) {
    print('Exception when calling AuthWebApi->webLogout: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **webRefresh**
> WebAuthTokens webRefresh()

Troca o refresh token do cookie spendly_refresh por um access token novo e um cookie novo

Cada refresh token vale uma vez. Reusar um já trocado encerra a sessão do dispositivo. Sem cookie ou com cookie inválido responde INVALID_REFRESH_TOKEN e apaga o cookie.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getAuthWebApi();

try {
    final response = api.webRefresh();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthWebApi->webRefresh: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**WebAuthTokens**](WebAuthTokens.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

