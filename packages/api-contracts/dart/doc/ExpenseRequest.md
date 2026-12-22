# spendly_api.model.ExpenseRequest

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**amountCents** | **int** | Valor total da compra em centavos | 
**cardId** | **String** | Cartão de crédito da compra; só vale com paymentMethod CREDIT e sem recurring (INVALID_CARD). Com cartão, a 1ª parcela vence no vencimento da fatura em que a compra entra e as demais nos vencimentos seguintes. Sem cartão, a 1ª vence na data da compra. | [optional] 
**categoryId** | **String** |  | 
**date** | [**Date**](Date.md) | Data da compra | 
**description** | **String** |  | 
**installmentCount** | **int** | Número de parcelas; 1 é compra à vista. A 1ª vence na data da compra e as demais nos meses seguintes; o resto da divisão em centavos fica na 1ª. | 
**paymentMethod** | **String** | Forma de pagamento: crédito, débito, PIX, dinheiro ou outros | 
**recurring** | **bool** | Despesa fixa: repete todo mês, sem parcelas. A API gera o lançamento de cada mês e usa a fixa na previsão de compromissos do Resumo. Ausente: na criação equivale a falso e na alteração mantém o estado atual. | [optional] 
**recurringScope** | **String** | Só na alteração de uma despesa fixa (com recurring verdadeiro): THIS muda apenas este lançamento; THIS_AND_FOLLOWING muda este, a fixa (meses ainda não abertos) e os lançamentos seguintes já gerados sem parcela paga. Meses anteriores nunca mudam. Ausente equivale a THIS_AND_FOLLOWING. | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


