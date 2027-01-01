# spendly_api.model.CardInvoiceDetail

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**amountCents** | **int** | Soma das parcelas da fatura, em centavos | 
**cardId** | **String** |  | 
**closingDate** | [**Date**](Date.md) | Dia em que a fatura fecha; compras a partir dele entram na fatura seguinte | 
**dueDate** | [**Date**](Date.md) |  | 
**month** | **String** | Mês de vencimento da fatura (AAAA-MM) | 
**purchases** | [**BuiltList&lt;CardInvoicePurchase&gt;**](CardInvoicePurchase.md) | Compras da fatura, da lançada por último para a lançada primeiro | 
**status** | **String** | OPEN antes do fechamento, CLOSED depois dele, PAID quando todas as parcelas estão pagas | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


