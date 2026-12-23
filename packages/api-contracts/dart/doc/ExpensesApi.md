# spendly_api.api.ExpensesApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createExpense**](ExpensesApi.md#createexpense) | **POST** /v1/expenses | Registra uma despesa no perfil ativo, em nome do usuário logado
[**deleteExpense**](ExpensesApi.md#deleteexpense) | **DELETE** /v1/expenses/{id} | Exclui uma despesa e suas parcelas
[**getExpense**](ExpensesApi.md#getexpense) | **GET** /v1/expenses/{id} | Devolve uma despesa
[**listDailyExpenses**](ExpensesApi.md#listdailyexpenses) | **GET** /v1/expenses/daily | Lista as tarefas do dia: parcelas que vencem na data e despesas compradas nela
[**listExpenses**](ExpensesApi.md#listexpenses) | **GET** /v1/expenses | Lista as despesas com parcela vencendo no mês, da compra mais recente para a mais antiga
[**moveExpense**](ExpensesApi.md#moveexpense) | **POST** /v1/expenses/{id}/move | Move a despesa do perfil ativo para o outro perfil (pessoal ou casal)
[**payInstallment**](ExpensesApi.md#payinstallment) | **POST** /v1/expenses/{id}/installments/{number}/pay | Marca a parcela como paga
[**unpayInstallment**](ExpensesApi.md#unpayinstallment) | **POST** /v1/expenses/{id}/installments/{number}/unpay | Volta a parcela para pendente
[**updateExpense**](ExpensesApi.md#updateexpense) | **PUT** /v1/expenses/{id} | Altera uma despesa


# **createExpense**
> Expense createExpense(expenseRequest, profile)

Registra uma despesa no perfil ativo, em nome do usuário logado

A categoria precisa ser do mesmo perfil e estar ativa (INVALID_CATEGORY). As parcelas são geradas na mesma operação.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getExpensesApi();
final ExpenseRequest expenseRequest = ; // ExpenseRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.createExpense(expenseRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ExpensesApi->createExpense: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **expenseRequest** | [**ExpenseRequest**](ExpenseRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Expense**](Expense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteExpense**
> deleteExpense(id, profile)

Exclui uma despesa e suas parcelas

Com parcela paga, responde EXPENSE_HAS_PAID_INSTALLMENTS para não perder o histórico.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getExpensesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    api.deleteExpense(id, profile);
} on DioException catch (e) {
    print('Exception when calling ExpensesApi->deleteExpense: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getExpense**
> Expense getExpense(id, profile)

Devolve uma despesa

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getExpensesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.getExpense(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ExpensesApi->getExpense: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Expense**](Expense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDailyExpenses**
> BuiltList<MonthlyExpense> listDailyExpenses(date, profile)

Lista as tarefas do dia: parcelas que vencem na data e despesas compradas nela

O dia de registro não conta: só a data da compra e o vencimento. Despesa comprada na data sem parcela vencendo nela vem com a 1ª parcela. Da compra mais recente para a mais antiga.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getExpensesApi();
final Date date = 2013-10-20; // Date | 
final String profile = profile_example; // String | 

try {
    final response = api.listDailyExpenses(date, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ExpensesApi->listDailyExpenses: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **date** | **Date**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**BuiltList&lt;MonthlyExpense&gt;**](MonthlyExpense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listExpenses**
> BuiltList<MonthlyExpense> listExpenses(month, categoryId, paymentMethod, cardId, withoutCard, profile)

Lista as despesas com parcela vencendo no mês, da compra mais recente para a mais antiga

Despesas do perfil ativo (pessoal ou casal). Cada item traz a parcela do mês; compra à vista entra no mês da compra.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getExpensesApi();
final String month = 2026-12; // String | 
final String categoryId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String paymentMethod = paymentMethod_example; // String | 
final String cardId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final bool withoutCard = true; // bool | 
final String profile = profile_example; // String | 

try {
    final response = api.listExpenses(month, categoryId, paymentMethod, cardId, withoutCard, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ExpensesApi->listExpenses: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **categoryId** | **String**|  | [optional] 
 **paymentMethod** | **String**|  | [optional] 
 **cardId** | **String**|  | [optional] 
 **withoutCard** | **bool**|  | [optional] 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**BuiltList&lt;MonthlyExpense&gt;**](MonthlyExpense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moveExpense**
> Expense moveExpense(id, moveExpenseRequest, profile)

Move a despesa do perfil ativo para o outro perfil (pessoal ou casal)

Mantém valor, data, parcelas e status de pagamento. A categoria e o cartão passam a ser os do perfil de destino (veja o corpo). Despesa do casal só pode ser movida por quem a registrou (FORBIDDEN); despesa fixa não se move (CONFLICT); sem conta compartilhada o destino casal responde FORBIDDEN. Trocar o cartão refaz as parcelas e responde EXPENSE_HAS_PAID_INSTALLMENTS se alguma estiver paga.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getExpensesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final MoveExpenseRequest moveExpenseRequest = ; // MoveExpenseRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.moveExpense(id, moveExpenseRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ExpensesApi->moveExpense: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **moveExpenseRequest** | [**MoveExpenseRequest**](MoveExpenseRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Expense**](Expense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **payInstallment**
> Expense payInstallment(id, number, profile)

Marca a parcela como paga

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getExpensesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final int number = 56; // int | 
final String profile = profile_example; // String | 

try {
    final response = api.payInstallment(id, number, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ExpensesApi->payInstallment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **number** | **int**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Expense**](Expense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **unpayInstallment**
> Expense unpayInstallment(id, number, profile)

Volta a parcela para pendente

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getExpensesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final int number = 56; // int | 
final String profile = profile_example; // String | 

try {
    final response = api.unpayInstallment(id, number, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ExpensesApi->unpayInstallment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **number** | **int**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Expense**](Expense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateExpense**
> Expense updateExpense(id, expenseRequest, profile)

Altera uma despesa

Pode manter uma categoria que foi arquivada depois, mas não trocar por outra arquivada. Mudar valor, data ou nº de parcelas refaz as parcelas e responde EXPENSE_HAS_PAID_INSTALLMENTS se alguma já estiver paga. Ao refazer, as parcelas usam o fechamento e o vencimento atuais do cartão.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getExpensesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ExpenseRequest expenseRequest = ; // ExpenseRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.updateExpense(id, expenseRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ExpensesApi->updateExpense: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **expenseRequest** | [**ExpenseRequest**](ExpenseRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Expense**](Expense.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

