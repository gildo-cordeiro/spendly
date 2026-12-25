# spendly_api.model.CategoryComparison

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**biggestDecrease** | [**CategoryChange**](CategoryChange.md) | Maior queda em reais entre categorias que já tinham gasto no mês anterior | [optional] 
**biggestIncrease** | [**CategoryChange**](CategoryChange.md) | Maior alta em reais entre categorias que já tinham gasto no mês anterior | [optional] 
**changeBasisPoints** | **int** | Variação do total em pontos-base; ausente sem gasto no mês anterior | [optional] 
**differenceCents** | **int** |  | 
**items** | [**BuiltList&lt;CategoryChange&gt;**](CategoryChange.md) | Categorias com gasto em algum dos dois meses, pela maior diferença absoluta | 
**month** | **String** |  | 
**previousMonth** | **String** |  | 
**previousTotalCents** | **int** |  | 
**totalCents** | **int** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


