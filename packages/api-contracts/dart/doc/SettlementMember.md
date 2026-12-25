# spendly_api.model.SettlementMember

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**balanceCents** | **int** | Saldo do mês já com os acertos: positivo a receber, negativo a pagar | 
**paidCents** | **int** | Quanto pagou das despesas do casal no mês, em centavos | 
**person** | [**SettlementPerson**](SettlementPerson.md) |  | 
**settledCents** | **int** | Acertos do mês: positivo quando entregou dinheiro ao outro, negativo quando recebeu | 
**shareBasisPoints** | **int** | Parte dele na divisão, em pontos-base | 
**shareCents** | **int** | Parte dele no total do mês, em centavos | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


