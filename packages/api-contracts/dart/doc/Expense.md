# spendly_api.model.Expense

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**amountCents** | **int** | Valor total da compra em centavos | 
**card** | [**Card**](Card.md) | Cartão da compra, quando informado | [optional] 
**category** | [**Category**](Category.md) |  | 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**date** | [**Date**](Date.md) |  | 
**description** | **String** |  | 
**firstInstallmentNumber** | **int** | Número da primeira parcela lançada; maior que 1 quando a compra entrou já em andamento | 
**id** | **String** |  | 
**installmentCount** | **int** |  | 
**installments** | [**BuiltList&lt;Installment&gt;**](Installment.md) | Parcelas em ordem; compra à vista tem uma só | 
**note** | **String** | Observação livre; ausente quando não há | [optional] 
**paidBy** | [**ExpenseAuthor**](ExpenseAuthor.md) | Quem pagou a despesa; é quem registrou, salvo no Casal quando outro integrante pagou | 
**paymentMethod** | **String** | Forma de pagamento: crédito, débito, PIX, dinheiro ou outros | 
**recurring** | **bool** | Despesa fixa, que se repete todo mês | 
**recurringUntil** | **String** | Mês (AAAA-MM) da última cobrança da despesa fixa; ausente quando não tem fim | [optional] 
**registeredBy** | [**ExpenseAuthor**](ExpenseAuthor.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


