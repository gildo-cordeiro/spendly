# spendly_api.model.InstallmentSchedule

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**cards** | [**BuiltList&lt;Card&gt;**](Card.md) | Cartões das compras do período, por nome; compras sem cartão não têm entrada aqui | 
**from** | **String** |  | 
**months** | [**BuiltList&lt;ScheduleMonth&gt;**](ScheduleMonth.md) | Um item por mês do período, inclusive os sem parcelas, em ordem | 
**purchases** | [**BuiltList&lt;SchedulePurchase&gt;**](SchedulePurchase.md) | Compras parceladas com parcela pendente a partir do mês inicial, da que acaba antes para a que acaba depois | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


