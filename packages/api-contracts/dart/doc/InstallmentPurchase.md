# spendly_api.model.InstallmentPurchase

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**amountCents** | **int** | Valor da parcela que vence no mês seguinte, em centavos | 
**category** | [**Category**](Category.md) |  | 
**description** | **String** |  | 
**dueDate** | [**Date**](Date.md) |  | 
**expenseId** | **String** |  | 
**installmentCount** | **int** |  | 
**nextNumber** | **int** | Número da parcela que vence no mês seguinte | 
**paidCount** | **int** | Parcelas já pagas da compra | 
**remainingCount** | **int** | Parcelas que restam depois da que vence no mês seguinte | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


