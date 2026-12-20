# spendly_api.model.BudgetStatus

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**amountCents** | **int** | Orçamento do mês em centavos | 
**balanceCents** | **int** | Orçamento menos o total do mês, em centavos; negativo quando estourou | 
**usedBasisPoints** | **int** | Parte do orçamento usada em pontos-base (10000 = 100%); passa de 10000 se estourou | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


