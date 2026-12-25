# spendly_api.model.CategoryChange

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**category** | [**Category**](Category.md) |  | 
**changeBasisPoints** | **int** | Variação sobre o mês anterior em pontos-base (10000 = 100%); ausente quando o mês anterior não teve gasto | [optional] 
**differenceCents** | **int** | Mês menos mês anterior, em centavos; negativo quando o gasto caiu | 
**previousTotalCents** | **int** | Mesma soma no mês anterior, em centavos | 
**totalCents** | **int** | Soma das parcelas da categoria que vencem no mês, em centavos | 
**trend** | **String** | UP, DOWN, SAME, NEW (sem gasto no mês anterior) ou NONE (sem gasto no mês) | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


