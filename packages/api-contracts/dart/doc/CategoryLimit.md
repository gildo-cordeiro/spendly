# spendly_api.model.CategoryLimit

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**limitCents** | **int** | Limite mensal em centavos | 
**remainingCents** | **int** | Limite menos gasto em centavos; negativo quando estourou | 
**status** | **String** | ON_TRACK até 80% usado, NEAR_LIMIT de 80% a 100%, EXCEEDED acima do limite | 
**usedBasisPoints** | **int** | Parte do limite usada em pontos-base (10000 = 100%) | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


