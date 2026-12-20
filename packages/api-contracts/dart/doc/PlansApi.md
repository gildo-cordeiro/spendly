# spendly_api.api.PlansApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**deleteMonthlyPlan**](PlansApi.md#deletemonthlyplan) | **DELETE** /v1/plans/{month} | Remove o planejamento do mês
[**getMonthlyPlan**](PlansApi.md#getmonthlyplan) | **GET** /v1/plans/{month} | Planejamento 50/30/20 do mês com os indicadores por grupo
[**repeatPreviousPlan**](PlansApi.md#repeatpreviousplan) | **POST** /v1/plans/{month}/repeat-previous | Repete no mês a renda e os percentuais do planejamento mais recente anterior a ele
[**setMonthlyPlan**](PlansApi.md#setmonthlyplan) | **PUT** /v1/plans/{month} | Define a renda e os percentuais do mês


# **deleteMonthlyPlan**
> deleteMonthlyPlan(month, profile)

Remove o planejamento do mês

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getPlansApi();
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    api.deleteMonthlyPlan(month, profile);
} on DioException catch (e) {
    print('Exception when calling PlansApi->deleteMonthlyPlan: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMonthlyPlan**
> MonthlyPlan getMonthlyPlan(month, profile)

Planejamento 50/30/20 do mês com os indicadores por grupo

Usa a renda e os percentuais guardados para o mês e só as parcelas que vencem nele. Responde NOT_FOUND quando o mês não tem planejamento.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getPlansApi();
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.getMonthlyPlan(month, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PlansApi->getMonthlyPlan: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**MonthlyPlan**](MonthlyPlan.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **repeatPreviousPlan**
> MonthlyPlan repeatPreviousPlan(month, profile)

Repete no mês a renda e os percentuais do planejamento mais recente anterior a ele

Sem planejamento anterior, responde NO_PREVIOUS_PLAN.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getPlansApi();
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.repeatPreviousPlan(month, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PlansApi->repeatPreviousPlan: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**MonthlyPlan**](MonthlyPlan.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setMonthlyPlan**
> MonthlyPlan setMonthlyPlan(month, planRequest, profile)

Define a renda e os percentuais do mês

Sem percentuais, vale 50/30/20. Os três juntos precisam somar 100% (INVALID_PERCENTAGES). Cada mês guarda a própria configuração, então mudar um mês não altera os anteriores.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getPlansApi();
final String month = 2026-12; // String | 
final PlanRequest planRequest = ; // PlanRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.setMonthlyPlan(month, planRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PlansApi->setMonthlyPlan: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **planRequest** | [**PlanRequest**](PlanRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**MonthlyPlan**](MonthlyPlan.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

