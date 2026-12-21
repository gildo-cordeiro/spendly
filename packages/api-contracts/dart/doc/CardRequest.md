# spendly_api.model.CardRequest

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**brand** | **String** | Bandeira do cartão | 
**closingDay** | **int** | Dia do mês em que a fatura fecha. Compras a partir desse dia entram na fatura seguinte; em meses mais curtos vale o último dia. | 
**color** | **String** |  | 
**dueDay** | **int** | Dia do mês em que a fatura vence. Se for maior que o dia de fechamento, vence no mês do fechamento; senão, no mês seguinte. | 
**lastDigits** | **String** | Últimos 4 dígitos do cartão; nunca envie o número completo | [optional] 
**name** | **String** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


