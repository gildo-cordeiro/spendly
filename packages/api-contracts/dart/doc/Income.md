# spendly_api.model.Income

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**amountCents** | **int** | Valor da receita em centavos | 
**categoryId** | **String** |  | [optional] 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**date** | [**Date**](Date.md) |  | 
**description** | **String** |  | 
**id** | **String** |  | 
**recurring** | **bool** | Receita fixa, que se repete todo mês | 
**recurringUntil** | **String** | Mês (AAAA-MM) do último lançamento da receita fixa; ausente quando não tem fim | [optional] 
**referenceMonth** | **String** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


