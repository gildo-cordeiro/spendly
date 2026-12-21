# spendly_api.model.IncomeRequest

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**amountCents** | **int** | Valor da receita em centavos | 
**categoryId** | **String** | Categoria de receita ativa do mesmo perfil | [optional] 
**date** | [**Date**](Date.md) | Data em que a receita entrou | 
**description** | **String** |  | 
**recurring** | **bool** | Receita fixa, que se repete todo mês; sem o campo, a alteração mantém o que já existe | [optional] 
**referenceMonth** | **String** | Mês do orçamento a que a receita pertence; sem ele, vale o mês da data | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


