# spendly_api.api.ConnectorsApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**decideConnectorAuthorization**](ConnectorsApi.md#decideconnectorauthorization) | **POST** /v1/oauth/consent | Autoriza ou recusa o aplicativo e devolve o endereço de retorno
[**previewConnectorAuthorization**](ConnectorsApi.md#previewconnectorauthorization) | **GET** /v1/oauth/consent | Mostra quem pede acesso à conta e o que será liberado


# **decideConnectorAuthorization**
> ConnectorAuthorizationResult decideConnectorAuthorization(connectorAuthorizationDecision)

Autoriza ou recusa o aplicativo e devolve o endereço de retorno

Só vale com a escolha explícita do usuário logado; ter sessão aberta não autoriza nada.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getConnectorsApi();
final ConnectorAuthorizationDecision connectorAuthorizationDecision = ; // ConnectorAuthorizationDecision | 

try {
    final response = api.decideConnectorAuthorization(connectorAuthorizationDecision);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConnectorsApi->decideConnectorAuthorization: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **connectorAuthorizationDecision** | [**ConnectorAuthorizationDecision**](ConnectorAuthorizationDecision.md)|  | 

### Return type

[**ConnectorAuthorizationResult**](ConnectorAuthorizationResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **previewConnectorAuthorization**
> ConnectorAuthorizationPreview previewConnectorAuthorization(clientId, redirectUri, responseType, codeChallenge, codeChallengeMethod, state)

Mostra quem pede acesso à conta e o que será liberado

Valida o pedido de conexão (aplicativo registrado, redirectUri exato, PKCE S256). INVALID_OAUTH_REQUEST quando algo não confere.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getConnectorsApi();
final String clientId = clientId_example; // String | 
final String redirectUri = redirectUri_example; // String | 
final String responseType = responseType_example; // String | 
final String codeChallenge = codeChallenge_example; // String | 
final String codeChallengeMethod = codeChallengeMethod_example; // String | 
final String state = state_example; // String | 

try {
    final response = api.previewConnectorAuthorization(clientId, redirectUri, responseType, codeChallenge, codeChallengeMethod, state);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConnectorsApi->previewConnectorAuthorization: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **clientId** | **String**|  | 
 **redirectUri** | **String**|  | 
 **responseType** | **String**|  | 
 **codeChallenge** | **String**|  | 
 **codeChallengeMethod** | **String**|  | 
 **state** | **String**|  | [optional] 

### Return type

[**ConnectorAuthorizationPreview**](ConnectorAuthorizationPreview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

