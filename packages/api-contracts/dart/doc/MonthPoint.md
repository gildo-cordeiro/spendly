# spendly_api.model.MonthPoint

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**balanceCents** | **int** | Receitas menos despesas do mês, em centavos; nulo com o controle desligado | [optional] 
**expensesCents** | **int** | Soma das parcelas que vencem no mês, em centavos | 
**incomeCents** | **int** | Receitas com mês de referência igual ao mês, em centavos; nulo com o controle de receitas desligado | [optional] 
**month** | **String** |  | 
**paidCents** | **int** | Parte das despesas do mês já marcada como paga, em centavos | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


