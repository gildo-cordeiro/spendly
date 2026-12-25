# spendly_api.model.ScheduleMonth

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**byCard** | [**BuiltList&lt;ScheduleCardTotal&gt;**](ScheduleCardTotal.md) | Totais do mês por cartão; cardId nulo agrupa as compras sem cartão | 
**endingCents** | **int** | Soma das últimas parcelas do mês, em centavos; é o que deixa de vencer no mês seguinte | 
**endingCount** | **int** | Quantidade de compras cuja última parcela vence no mês | 
**items** | [**BuiltList&lt;ScheduleItem&gt;**](ScheduleItem.md) | Parcelas do mês, da maior para a menor | 
**month** | **String** |  | 
**pendingCents** | **int** | Parte do total ainda não paga, em centavos | 
**totalCents** | **int** | Soma das parcelas de compras parceladas que vencem no mês, em centavos | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


