# spendly_api.api.CardsApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**archiveCard**](CardsApi.md#archivecard) | **POST** /v1/cards/{id}/archive | Arquiva o cartão
[**createCard**](CardsApi.md#createcard) | **POST** /v1/cards | Cadastra um cartão
[**getCard**](CardsApi.md#getcard) | **GET** /v1/cards/{id} | Devolve um cartão do perfil ativo
[**getCardInvoice**](CardsApi.md#getcardinvoice) | **GET** /v1/cards/{id}/invoices/{month} | Devolve a fatura de um cartão em um mês, com as compras
[**listCardInvoices**](CardsApi.md#listcardinvoices) | **GET** /v1/cards/invoices | Lista as faturas dos cartões ativos do perfil ativo
[**listCards**](CardsApi.md#listcards) | **GET** /v1/cards | Lista os cartões do perfil ativo, em ordem alfabética
[**payCardInvoice**](CardsApi.md#paycardinvoice) | **POST** /v1/cards/{id}/invoices/{month}/pay | Marca como pagas as parcelas do cartão que vencem no mês da fatura
[**unarchiveCard**](CardsApi.md#unarchivecard) | **POST** /v1/cards/{id}/unarchive | Reativa um cartão arquivado
[**unpayCardInvoice**](CardsApi.md#unpaycardinvoice) | **POST** /v1/cards/{id}/invoices/{month}/unpay | Desfaz o pagamento da fatura do mês
[**updateCard**](CardsApi.md#updatecard) | **PUT** /v1/cards/{id} | Altera um cartão


# **archiveCard**
> Card archiveCard(id, profile)

Arquiva o cartão

Some da lista padrão e de novas despesas, mas o histórico continua ligado a ele.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCardsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.archiveCard(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CardsApi->archiveCard: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Card**](Card.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createCard**
> Card createCard(cardRequest, profile)

Cadastra um cartão

O nome não pode repetir o de outro cartão ativo do mesmo perfil (CARD_NAME_TAKEN).

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCardsApi();
final CardRequest cardRequest = ; // CardRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.createCard(cardRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CardsApi->createCard: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cardRequest** | [**CardRequest**](CardRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Card**](Card.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getCard**
> Card getCard(id, profile)

Devolve um cartão do perfil ativo

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCardsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.getCard(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CardsApi->getCard: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Card**](Card.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getCardInvoice**
> CardInvoiceDetail getCardInvoice(id, month, profile)

Devolve a fatura de um cartão em um mês, com as compras

A fatura é identificada pelo mês de vencimento (AAAA-MM) e vale para qualquer mês, também sem compras. Cada compra traz a parcela que cai nela. Cartão arquivado também responde.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCardsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.getCardInvoice(id, month, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CardsApi->getCardInvoice: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**CardInvoiceDetail**](CardInvoiceDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listCardInvoices**
> BuiltList<CardInvoiceSummary> listCardInvoices(profile)

Lista as faturas dos cartões ativos do perfil ativo

Traz as faturas com vencimento até o próximo vencimento de cada cartão que ainda têm parcela pendente (as atrasadas inclusive) e as pagas desde o mês passado, para poder desfazer. O mês da fatura é o do vencimento das parcelas; o valor é a soma delas. Ordem: cartão e mês.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCardsApi();
final String profile = profile_example; // String | 

try {
    final response = api.listCardInvoices(profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CardsApi->listCardInvoices: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**BuiltList&lt;CardInvoiceSummary&gt;**](CardInvoiceSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listCards**
> BuiltList<Card> listCards(includeArchived, profile)

Lista os cartões do perfil ativo, em ordem alfabética

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCardsApi();
final bool includeArchived = true; // bool | 
final String profile = profile_example; // String | 

try {
    final response = api.listCards(includeArchived, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CardsApi->listCards: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **includeArchived** | **bool**|  | [optional] [default to false]
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**BuiltList&lt;Card&gt;**](Card.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **payCardInvoice**
> CardInvoice payCardInvoice(id, month, profile)

Marca como pagas as parcelas do cartão que vencem no mês da fatura

A fatura é identificada pelo mês de vencimento (AAAA-MM). Parcelas que já estavam pagas ficam como estão; installmentCount é quantas parcelas passaram a pagas (0 se nenhuma).

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCardsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.payCardInvoice(id, month, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CardsApi->payCardInvoice: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**CardInvoice**](CardInvoice.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **unarchiveCard**
> Card unarchiveCard(id, profile)

Reativa um cartão arquivado

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCardsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.unarchiveCard(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CardsApi->unarchiveCard: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Card**](Card.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **unpayCardInvoice**
> CardInvoice unpayCardInvoice(id, month, profile)

Desfaz o pagamento da fatura do mês

Volta para pendente só as parcelas que o pagamento da fatura marcou; as que já estavam pagas antes continuam pagas. installmentCount é quantas voltaram a pendentes.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCardsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.unpayCardInvoice(id, month, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CardsApi->unpayCardInvoice: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**CardInvoice**](CardInvoice.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateCard**
> Card updateCard(id, cardRequest, profile)

Altera um cartão

Mudar fechamento ou vencimento vale só para compras novas ou refeitas; as parcelas já geradas mantêm suas datas.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCardsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final CardRequest cardRequest = ; // CardRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.updateCard(id, cardRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CardsApi->updateCard: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **cardRequest** | [**CardRequest**](CardRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Card**](Card.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

