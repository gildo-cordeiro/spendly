# spendly_api.model.Expense

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**amountCents** | **int** | Valor total da compra em centavos | 
**category** | [**Category**](Category.md) |  | 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**date** | [**Date**](Date.md) |  | 
**description** | **String** |  | 
**id** | **String** |  | 
**installmentCount** | **int** |  | 
**installments** | [**BuiltList&lt;Installment&gt;**](Installment.md) | Parcelas em ordem; compra à vista tem uma só | 
**paymentMethod** | **String** | Forma de pagamento: crédito, débito, PIX, dinheiro ou outros | 
**registeredBy** | [**ExpenseAuthor**](ExpenseAuthor.md) |  | 
**scope** | **String** | Despesa pessoal ou compartilhada com a conta do casal | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


