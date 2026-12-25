# spendly_api.model.SchedulePurchase

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**cardId** | **String** | Cartão da compra; nulo quando não há | [optional] 
**category** | [**Category**](Category.md) |  | 
**description** | **String** |  | 
**expenseId** | **String** |  | 
**installmentCents** | **int** | Valor da próxima parcela pendente, em centavos | 
**installmentCount** | **int** |  | 
**lastDueDate** | [**Date**](Date.md) | Vencimento da última parcela | 
**nextDueDate** | [**Date**](Date.md) | Vencimento da próxima parcela pendente | 
**nextNumber** | **int** | Número da próxima parcela pendente | 
**paidCount** | **int** | Parcelas já pagas, contando as anteriores à primeira lançada | 
**remainingCents** | **int** | Soma das parcelas ainda pendentes, em centavos | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


