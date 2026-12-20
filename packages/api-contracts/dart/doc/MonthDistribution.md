# spendly_api.model.MonthDistribution

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**byCategory** | [**BuiltList&lt;CategoryShare&gt;**](CategoryShare.md) | Categorias com gasto no mês, da maior para a menor | 
**byPaymentMethod** | [**BuiltList&lt;PaymentMethodShare&gt;**](PaymentMethodShare.md) | As cinco formas de pagamento, sempre presentes | 
**month** | **String** |  | 
**totalCents** | **int** | Soma das parcelas que vencem no mês, em centavos | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


