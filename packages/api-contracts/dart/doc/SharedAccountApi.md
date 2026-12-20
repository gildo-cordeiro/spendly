# spendly_api.api.SharedAccountApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**acceptSharedAccountInvitation**](SharedAccountApi.md#acceptsharedaccountinvitation) | **POST** /v1/shared-account/invitations/accept | Aceita o convite e entra na conta compartilhada
[**cancelSharedAccountInvitation**](SharedAccountApi.md#cancelsharedaccountinvitation) | **DELETE** /v1/shared-account/invitations/{id} | Cancela um convite pendente
[**createSharedAccount**](SharedAccountApi.md#createsharedaccount) | **POST** /v1/shared-account | Cria a conta compartilhada
[**declineSharedAccountInvitation**](SharedAccountApi.md#declinesharedaccountinvitation) | **POST** /v1/shared-account/invitations/decline | Recusa o convite
[**getSharedAccount**](SharedAccountApi.md#getsharedaccount) | **GET** /v1/shared-account | Devolve a conta compartilhada do usuário logado
[**inspectSharedAccountInvitation**](SharedAccountApi.md#inspectsharedaccountinvitation) | **POST** /v1/shared-account/invitations/inspect | Mostra quem convidou e para qual conta, antes de aceitar
[**inviteToSharedAccount**](SharedAccountApi.md#invitetosharedaccount) | **POST** /v1/shared-account/invitations | Convida uma pessoa por e-mail para a conta compartilhada
[**leaveSharedAccount**](SharedAccountApi.md#leavesharedaccount) | **DELETE** /v1/shared-account/membership | Sai da conta compartilhada
[**listSharedAccountInvitations**](SharedAccountApi.md#listsharedaccountinvitations) | **GET** /v1/shared-account/invitations | Lista os convites pendentes da conta


# **acceptSharedAccountInvitation**
> SharedAccount acceptSharedAccountInvitation(invitationTokenRequest)

Aceita o convite e entra na conta compartilhada

Exige login com o e-mail convidado. Respostas: INVALID_INVITATION, ALREADY_IN_SHARED_ACCOUNT e SHARED_ACCOUNT_FULL.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSharedAccountApi();
final InvitationTokenRequest invitationTokenRequest = ; // InvitationTokenRequest | 

try {
    final response = api.acceptSharedAccountInvitation(invitationTokenRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SharedAccountApi->acceptSharedAccountInvitation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **invitationTokenRequest** | [**InvitationTokenRequest**](InvitationTokenRequest.md)|  | 

### Return type

[**SharedAccount**](SharedAccount.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **cancelSharedAccountInvitation**
> cancelSharedAccountInvitation(id)

Cancela um convite pendente

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSharedAccountApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.cancelSharedAccountInvitation(id);
} on DioException catch (e) {
    print('Exception when calling SharedAccountApi->cancelSharedAccountInvitation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createSharedAccount**
> SharedAccount createSharedAccount(sharedAccountRequest)

Cria a conta compartilhada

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

# **declineSharedAccountInvitation**
> declineSharedAccountInvitation(invitationTokenRequest)

Recusa o convite

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSharedAccountApi();
final InvitationTokenRequest invitationTokenRequest = ; // InvitationTokenRequest | 

try {
    api.declineSharedAccountInvitation(invitationTokenRequest);
} on DioException catch (e) {
    print('Exception when calling SharedAccountApi->declineSharedAccountInvitation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **invitationTokenRequest** | [**InvitationTokenRequest**](InvitationTokenRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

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

# **inspectSharedAccountInvitation**
> InvitationPreview inspectSharedAccountInvitation(invitationTokenRequest)

Mostra quem convidou e para qual conta, antes de aceitar

Só funciona para quem está logado com o e-mail convidado; senão, INVALID_INVITATION.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSharedAccountApi();
final InvitationTokenRequest invitationTokenRequest = ; // InvitationTokenRequest | 

try {
    final response = api.inspectSharedAccountInvitation(invitationTokenRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SharedAccountApi->inspectSharedAccountInvitation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **invitationTokenRequest** | [**InvitationTokenRequest**](InvitationTokenRequest.md)|  | 

### Return type

[**InvitationPreview**](InvitationPreview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **inviteToSharedAccount**
> SharedAccountInvitation inviteToSharedAccount(invitationRequest)

Convida uma pessoa por e-mail para a conta compartilhada

A resposta é a mesma exista ou não conta com o e-mail. Um novo convite cancela o pendente. Respostas: SHARED_ACCOUNT_FULL (já são duas pessoas) e INVITATION_TOO_SOON.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSharedAccountApi();
final InvitationRequest invitationRequest = ; // InvitationRequest | 

try {
    final response = api.inviteToSharedAccount(invitationRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SharedAccountApi->inviteToSharedAccount: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **invitationRequest** | [**InvitationRequest**](InvitationRequest.md)|  | 

### Return type

[**SharedAccountInvitation**](SharedAccountInvitation.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **leaveSharedAccount**
> leaveSharedAccount()

Sai da conta compartilhada

Qualquer integrante pode sair quando quiser. Perde o acesso à conta, mantém os registros pessoais, e os registros da conta ficam com quem permanece. Convites pendentes feitos por quem sai são cancelados. Sem conta, responde NOT_FOUND.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSharedAccountApi();

try {
    api.leaveSharedAccount();
} on DioException catch (e) {
    print('Exception when calling SharedAccountApi->leaveSharedAccount: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listSharedAccountInvitations**
> BuiltList<SharedAccountInvitation> listSharedAccountInvitations()

Lista os convites pendentes da conta

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSharedAccountApi();

try {
    final response = api.listSharedAccountInvitations();
    print(response);
} on DioException catch (e) {
    print('Exception when calling SharedAccountApi->listSharedAccountInvitations: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**BuiltList&lt;SharedAccountInvitation&gt;**](SharedAccountInvitation.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

