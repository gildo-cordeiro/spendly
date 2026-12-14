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
[**getCategory**](CategoriesApi.md#getcategory) | **GET** /v1/categories/{id} | Devolve uma categoria do usuário
[**listCategories**](CategoriesApi.md#listcategories) | **GET** /v1/categories | Lista as categorias do usuário, em ordem alfabética
[**unarchiveCategory**](CategoriesApi.md#unarchivecategory) | **POST** /v1/categories/{id}/unarchive | Reativa uma categoria arquivada
[**updateCategory**](CategoriesApi.md#updatecategory) | **PUT** /v1/categories/{id} | Altera nome, cor, ícone e grupo 50/30/20


# **archiveCategory**
> Category archiveCategory(id)

Arquiva a categoria

Some da lista padrão e de novas despesas, mas o histórico continua ligado a ela.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.archiveCategory(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->archiveCategory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**Category**](Category.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createCategory**
> Category createCategory(categoryRequest)

Cria uma categoria

O nome não pode repetir o de outra categoria ativa do usuário (CATEGORY_NAME_TAKEN).

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final CategoryRequest categoryRequest = ; // CategoryRequest | 

try {
    final response = api.createCategory(categoryRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->createCategory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **categoryRequest** | [**CategoryRequest**](CategoryRequest.md)|  | 

### Return type

[**Category**](Category.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteCategory**
> deleteCategory(id)

Exclui a categoria

Categoria com despesas não poderá ser excluída quando as despesas existirem; use o arquivamento.

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.deleteCategory(id);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->deleteCategory: $e\n');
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

# **getCategory**
> Category getCategory(id)

Devolve uma categoria do usuário

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.getCategory(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->getCategory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**Category**](Category.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listCategories**
> BuiltList<Category> listCategories(includeArchived)

Lista as categorias do usuário, em ordem alfabética

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final bool includeArchived = true; // bool | 

try {
    final response = api.listCategories(includeArchived);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->listCategories: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **includeArchived** | **bool**|  | [optional] [default to false]

### Return type

[**BuiltList&lt;Category&gt;**](Category.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **unarchiveCategory**
> Category unarchiveCategory(id)

Reativa uma categoria arquivada

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.unarchiveCategory(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoriesApi->unarchiveCategory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**Category**](Category.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateCategory**
> Category updateCategory(id, categoryRequest)

Altera nome, cor, ícone e grupo 50/30/20

### Example
```dart
import 'package:spendly_api/api.dart';

final api = SpendlyApi().getCategoriesApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final CategoryRequest categoryRequest = ; // CategoryRequest | 

try {
    final response = api.updateCategory(id, categoryRequest);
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

### Return type

[**Category**](Category.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

