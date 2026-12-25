# spendly_api.model.ScheduleMonth

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**endingCents** | **int** | Soma das últimas parcelas do mês, em centavos; é o que deixa de vencer no mês seguinte | 
**items** | [**BuiltList&lt;ScheduleItem&gt;**](ScheduleItem.md) | Parcelas do mês, da maior para a menor | 
**month** | **String** |  | 
**pendingCents** | **int** | Parte do total ainda não paga, em centavos | 
**totalCents** | **int** | Soma das parcelas de compras parceladas que vencem no mês, em centavos | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


