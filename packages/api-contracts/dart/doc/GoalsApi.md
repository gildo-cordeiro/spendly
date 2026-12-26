# spendly_api.api.GoalsApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**archiveGoal**](GoalsApi.md#archivegoal) | **POST** /v1/goals/{id}/archive | Arquiva a meta, preservando o histórico de aportes
[**createGoal**](GoalsApi.md#creategoal) | **POST** /v1/goals | Cria uma meta no perfil ativo
[**createGoalContribution**](GoalsApi.md#creategoalcontribution) | **POST** /v1/goals/{id}/contributions | Guarda dinheiro na meta, tirando-o do saldo do mês
[**createGoalWithdrawal**](GoalsApi.md#creategoalwithdrawal) | **POST** /v1/goals/{id}/withdrawals | Retira dinheiro da meta, devolvendo-o ao saldo do mês
[**createGoalYieldAdjustment**](GoalsApi.md#creategoalyieldadjustment) | **POST** /v1/goals/{id}/yield-adjustments | Ajusta a reserva ao saldo real do banco
[**deleteGoalContribution**](GoalsApi.md#deletegoalcontribution) | **DELETE** /v1/goals/{id}/contributions/{contributionId} | Remove um aporte registrado por engano
[**getGoal**](GoalsApi.md#getgoal) | **GET** /v1/goals/{id} | Devolve uma meta com seus aportes
[**listGoals**](GoalsApi.md#listgoals) | **GET** /v1/goals | Lista as metas do perfil ativo, da mais recente para a mais antiga
[**unarchiveGoal**](GoalsApi.md#unarchivegoal) | **POST** /v1/goals/{id}/unarchive | Reativa uma meta arquivada
[**updateGoal**](GoalsApi.md#updategoal) | **PUT** /v1/goals/{id} | Altera nome, valor e prazo da meta
[**updateGoalContributionKind**](GoalsApi.md#updategoalcontributionkind) | **PUT** /v1/goals/{id}/contributions/{contributionId}/kind | Marca um depósito como rendimento (ou volta a depósito)


# **archiveGoal**
> GoalDetail archiveGoal(id, profile)

Arquiva a meta, preservando o histórico de aportes

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getGoalsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.archiveGoal(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GoalsApi->archiveGoal: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createGoal**
> GoalDetail createGoal(goalRequest, profile)

Cria uma meta no perfil ativo

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getGoalsApi();
final GoalRequest goalRequest = ; // GoalRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.createGoal(goalRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GoalsApi->createGoal: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **goalRequest** | [**GoalRequest**](GoalRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createGoalContribution**
> GoalDetail createGoalContribution(id, contributionRequest, profile)

Guarda dinheiro na meta, tirando-o do saldo do mês

É uma transferência: reduz o saldo do mês, sem contar como despesa.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getGoalsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ContributionRequest contributionRequest = ; // ContributionRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.createGoalContribution(id, contributionRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GoalsApi->createGoalContribution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **contributionRequest** | [**ContributionRequest**](ContributionRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createGoalWithdrawal**
> GoalDetail createGoalWithdrawal(id, withdrawalRequest, profile)

Retira dinheiro da meta, devolvendo-o ao saldo do mês

É uma transferência: soma ao saldo do mês, sem contar como receita. Não pode passar do guardado.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getGoalsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final WithdrawalRequest withdrawalRequest = ; // WithdrawalRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.createGoalWithdrawal(id, withdrawalRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GoalsApi->createGoalWithdrawal: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **withdrawalRequest** | [**WithdrawalRequest**](WithdrawalRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createGoalYieldAdjustment**
> GoalDetail createGoalYieldAdjustment(id, yieldAdjustmentRequest, profile)

Ajusta a reserva ao saldo real do banco

Rendimento a mais vira receita Rendimento e o mesmo valor guardado, sem mudar o saldo do mês. Rendimento a menos só reduz a reserva. Só vale para a reserva de emergência.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getGoalsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final YieldAdjustmentRequest yieldAdjustmentRequest = ; // YieldAdjustmentRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.createGoalYieldAdjustment(id, yieldAdjustmentRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GoalsApi->createGoalYieldAdjustment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **yieldAdjustmentRequest** | [**YieldAdjustmentRequest**](YieldAdjustmentRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteGoalContribution**
> GoalDetail deleteGoalContribution(id, contributionId, profile)

Remove um aporte registrado por engano

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getGoalsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String contributionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.deleteGoalContribution(id, contributionId, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GoalsApi->deleteGoalContribution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **contributionId** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getGoal**
> GoalDetail getGoal(id, profile)

Devolve uma meta com seus aportes

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getGoalsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.getGoal(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GoalsApi->getGoal: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listGoals**
> BuiltList<Goal> listGoals(includeArchived, profile)

Lista as metas do perfil ativo, da mais recente para a mais antiga

Por padrão sem as arquivadas. O progresso vem da soma dos aportes manuais.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getGoalsApi();
final bool includeArchived = true; // bool | 
final String profile = profile_example; // String | 

try {
    final response = api.listGoals(includeArchived, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GoalsApi->listGoals: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **includeArchived** | **bool**|  | [optional] [default to false]
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**BuiltList&lt;Goal&gt;**](Goal.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **unarchiveGoal**
> GoalDetail unarchiveGoal(id, profile)

Reativa uma meta arquivada

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getGoalsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.unarchiveGoal(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GoalsApi->unarchiveGoal: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateGoal**
> GoalDetail updateGoal(id, goalRequest, profile)

Altera nome, valor e prazo da meta

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getGoalsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final GoalRequest goalRequest = ; // GoalRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.updateGoal(id, goalRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GoalsApi->updateGoal: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **goalRequest** | [**GoalRequest**](GoalRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateGoalContributionKind**
> GoalDetail updateGoalContributionKind(id, contributionId, contributionKindRequest, profile)

Marca um depósito como rendimento (ou volta a depósito)

Só muda a etiqueta e o ponto de partida da estimativa; valores e saldo do mês não mudam.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getGoalsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String contributionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ContributionKindRequest contributionKindRequest = ; // ContributionKindRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.updateGoalContributionKind(id, contributionId, contributionKindRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GoalsApi->updateGoalContributionKind: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **contributionId** | **String**|  | 
 **contributionKindRequest** | [**ContributionKindRequest**](ContributionKindRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**GoalDetail**](GoalDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

