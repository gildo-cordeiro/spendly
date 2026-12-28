# spendly_api.model.Spendable

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**accountBalanceCents** | **int** | Saldo da conta hoje, em centavos: ponto de partida mais receitas, menos pagamentos e metas | 
**payableCents** | **int** | Soma do que vence até essa data e não foi pago, em centavos | 
**payables** | [**BuiltList&lt;Payable&gt;**](Payable.md) |  | 
**pendingReceipts** | [**BuiltList&lt;PendingIncome&gt;**](PendingIncome.md) | Receitas que vencem nos próximos dias e podem já ter caído | 
**savingsMissingCents** | **int** | O que falta guardar no mês para cumprir o plano de poupança, sem contar rendimento, em centavos | 
**spendableCents** | **int** | Quanto pode gastar, em centavos; negativo quando falta dinheiro | 
**until** | [**Date**](Date.md) | Último dia considerado: o dia antes do próximo salário que ainda não caiu | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


