# spendly_api.api.CategoriesApi

## Load the API package
```dart
import 'package:spendly_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**archiveCategory**](CategoriesApi.md#archivecategory) | **POST** /v1/categories/{id}/archive | Arquiva a categoria
[**createCategory**](CategoriesApi.md#createcategory) | **POST** /v1/categories | Cria uma categoria
[**deleteCategory**](CategoriesApi.md#deletecategory) | **DELETE** /v1/categories/{id} | Exclui a categoria
[**getCategory**](CategoriesApi.md#getcategory) | **GET** /v1/categories/{id} | Devolve uma categoria do perfil ativo
[**getCategoryComparison**](CategoriesApi.md#getcategorycomparison) | **GET** /v1/categories/comparison | Compara o gasto por categoria com o mês anterior
[**listCategories**](CategoriesApi.md#listcategories) | **GET** /v1/categories | Lista as categorias do perfil ativo, em ordem alfabética
[**listCategorySpending**](CategoriesApi.md#listcategoryspending) | **GET** /v1/categories/spending | Total gasto por categoria no mês
[**unarchiveCategory**](CategoriesApi.md#unarchivecategory) | **POST** /v1/categories/{id}/unarchive | Reativa uma categoria arquivada
[**updateCategory**](CategoriesApi.md#updatecategory) | **PUT** /v1/categories/{id} | Altera nome, cor, ícone e grupo 50/30/20


# **archiveCategory**
> Category archiveCategory(id, profile)

Arquiva a categoria

Some da lista padrão e de novas despesas, mas o histórico continua ligado a ela.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.archiveCategory(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->archiveCategory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Category**](Category.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createCategory**
> Category createCategory(categoryRequest, profile)

Cria uma categoria

O nome não pode repetir o de outra categoria ativa do mesmo perfil (CATEGORY_NAME_TAKEN).

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final CategoryRequest categoryRequest = ; // CategoryRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.createCategory(categoryRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->createCategory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **categoryRequest** | [**CategoryRequest**](CategoryRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Category**](Category.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteCategory**
> deleteCategory(id, moveExpensesTo, profile)

Exclui a categoria

Com despesas, responde CATEGORY_IN_USE, a menos que moveExpensesTo indique outra categoria ativa para receber as despesas. Para manter o histórico na categoria, arquive.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String moveExpensesTo = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    api.deleteCategory(id, moveExpensesTo, profile);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->deleteCategory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **moveExpensesTo** | **String**|  | [optional] 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getCategory**
> Category getCategory(id, profile)

Devolve uma categoria do perfil ativo

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.getCategory(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->getCategory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Category**](Category.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getCategoryComparison**
> CategoryComparison getCategoryComparison(month, profile)

Compara o gasto por categoria com o mês anterior

Categorias do perfil ativo com gasto no mês ou no anterior, pela maior diferença em reais. Soma as parcelas que vencem em cada mês.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.getCategoryComparison(month, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->getCategoryComparison: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**CategoryComparison**](CategoryComparison.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listCategories**
> BuiltList<Category> listCategories(includeArchived, kind, profile)

Lista as categorias do perfil ativo, em ordem alfabética

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final bool includeArchived = true; // bool | 
final String kind = kind_example; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.listCategories(includeArchived, kind, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->listCategories: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **includeArchived** | **bool**|  | [optional] [default to false]
 **kind** | **String**|  | [optional] [default to 'EXPENSE']
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**BuiltList&lt;Category&gt;**](Category.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listCategorySpending**
> BuiltList<CategorySpending> listCategorySpending(month, profile)

Total gasto por categoria no mês

Só categorias com despesas do perfil ativo no mês, da maior para a menor. Soma as parcelas que vencem no mês.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final String month = 2026-12; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.listCategorySpending(month, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->listCategorySpending: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **month** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**BuiltList&lt;CategorySpending&gt;**](CategorySpending.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **unarchiveCategory**
> Category unarchiveCategory(id, profile)

Reativa uma categoria arquivada

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String profile = profile_example; // String | 

try {
    final response = api.unarchiveCategory(id, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->unarchiveCategory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Category**](Category.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateCategory**
> Category updateCategory(id, categoryRequest, profile)

Altera nome, cor, ícone e grupo 50/30/20

O tipo da categoria não muda; categorias de receita ignoram o grupo.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final CategoryRequest categoryRequest = ; // CategoryRequest | 
final String profile = profile_example; // String | 

try {
    final response = api.updateCategory(id, categoryRequest, profile);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->updateCategory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **categoryRequest** | [**CategoryRequest**](CategoryRequest.md)|  | 
 **profile** | **String**|  | [optional] [default to 'PERSONAL']

### Return type

[**Category**](Category.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

