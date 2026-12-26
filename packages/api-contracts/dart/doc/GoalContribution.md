# spendly_api.model.GoalContribution

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**amountCents** | **int** | Valor em centavos: positivo é guardado, negativo é retirada | 
**automatic** | **bool** | true quando o Spendly lançou o rendimento sozinho no fim do mês | 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**date** | [**Date**](Date.md) |  | 
**id** | **String** |  | 
**kind** | **String** | Depósito, retirada ou rendimento | 
**note** | **String** |  | [optional] 
**registeredBy** | **String** |  | 
**registeredByName** | **String** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


