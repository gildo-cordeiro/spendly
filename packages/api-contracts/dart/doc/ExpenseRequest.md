# spendly_api.model.ExpenseRequest

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**amountCents** | **int** | Valor total da compra em centavos | 
**categoryId** | **String** |  | 
**date** | [**Date**](Date.md) | Data da compra | 
**description** | **String** |  | 
**installmentCount** | **int** | Número de parcelas; 1 é compra à vista. A 1ª vence na data da compra e as demais nos meses seguintes; o resto da divisão em centavos fica na 1ª. | 
**paymentMethod** | **String** | Forma de pagamento: crédito, débito, PIX, dinheiro ou outros | 
**scope** | **String** | Despesa pessoal ou compartilhada com a conta do casal | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


