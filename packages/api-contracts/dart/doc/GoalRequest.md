# spendly_api.model.GoalRequest

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**cdiPercent** | **int** | Quanto do CDI a caixinha da reserva rende, em %; padrão 100 | [optional] 
**deadline** | [**Date**](Date.md) | Prazo opcional | [optional] 
**emergencyReserve** | **bool** | Marca a meta como reserva de emergência (uma ativa por perfil) | [optional] 
**name** | **String** |  | 
**reserveTargetMonths** | **int** | Meses de gastos essenciais que a reserva deve cobrir; padrão 6 | [optional] 
**targetCents** | **int** | Valor da meta em centavos; na reserva de emergência é calculado pela API e só vale sem histórico de gastos | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


