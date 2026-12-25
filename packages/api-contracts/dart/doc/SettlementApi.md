# spendly_api.api.SettlementApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createSettlementPayment**](SettlementApi.md#createsettlementpayment) | **POST** /v1/shared-account/settlement/payments | Registra um acerto entre os dois do casal
[**deleteSettlementPayment**](SettlementApi.md#deletesettlementpayment) | **DELETE** /v1/shared-account/settlement/payments/{id} | Remove um acerto registrado
[**getSettlement**](SettlementApi.md#getsettlement) | **GET** /v1/shared-account/settlement | Devolve o acerto de contas do casal no mês
[**updateSettlementSettings**](SettlementApi.md#updatesettlementsettings) | **PUT** /v1/shared-account/settlement/settings | Liga ou desliga o acerto e define a regra de divisão


# **createSettlementPayment**
> createSettlementPayment(settlementPaymentRequest)

Registra um acerto entre os dois do casal

O pagamento abate o saldo do mês informado. payerId precisa ser integrante (INVALID_PAYER).

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSettlementApi();
final SettlementPaymentRequest settlementPaymentRequest = ; // SettlementPaymentRequest | 

try {
    api.createSettlementPayment(settlementPaymentRequest);
} on DioException catch (e) {
    print('Exception when calling SettlementApi->createSettlementPayment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **settlementPaymentRequest** | [**SettlementPaymentRequest**](SettlementPaymentRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteSettlementPayment**
> deleteSettlementPayment(id)

Remove um acerto registrado

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSettlementApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.deleteSettlementPayment(id);
} on DioException catch (e) {
    print('Exception when calling SettlementApi->deleteSettlementPayment: $e\n');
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

# **getSettlement**
> Settlement getSettlement(month)

Devolve o acerto de contas do casal no mês

Soma o que cada integrante pagou nas despesas do casal que vencem no mês, divide pela regra em vigor e desconta os acertos já registrados para o mês. Sem conta compartilhada, responde NOT_FOUND.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSettlementApi();
final String month = 2026-12; // String | 

try {
    final response = api.getSettlement(month);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettlementApi->getSettlement: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 

### Return type

[**Settlement**](Settlement.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateSettlementSettings**
> updateSettlementSettings(settlementSettingsRequest)

Liga ou desliga o acerto e define a regra de divisão

Qualquer integrante pode alterar. Com split, grava a regra a partir de effectiveFrom, sem mexer nas regras de meses anteriores.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getSettlementApi();
final SettlementSettingsRequest settlementSettingsRequest = ; // SettlementSettingsRequest | 

try {
    api.updateSettlementSettings(settlementSettingsRequest);
} on DioException catch (e) {
    print('Exception when calling SettlementApi->updateSettlementSettings: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **settlementSettingsRequest** | [**SettlementSettingsRequest**](SettlementSettingsRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

