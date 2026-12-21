# spendly_api.model.BudgetStatus

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**amountCents** | **int** | Teto de gastos do mês em centavos | 
**balanceCents** | **int** | Teto menos os gastos fora da poupança, em centavos; negativo quando estourou | 
**usedBasisPoints** | **int** | Parte do teto usada em pontos-base (10000 = 100%); passa de 10000 se estourou | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


