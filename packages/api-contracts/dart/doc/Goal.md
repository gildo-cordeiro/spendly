# spendly_api.model.Goal

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**archived** | **bool** |  | 
**cdiPercent** | **int** | Quanto do CDI a caixinha rende, em %; só na reserva | [optional] 
**coverageMonthsHundredths** | **int** | Meses de gastos essenciais cobertos pelo guardado, em centésimos (340 = 3,4 meses); só na reserva | [optional] 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**deadline** | [**Date**](Date.md) |  | [optional] 
**emergencyReserve** | **bool** | Marca a reserva de emergência do perfil | 
**id** | **String** |  | 
**monthlyEssentialCents** | **int** | Gastos essenciais mensais (média dos últimos 3 meses com gasto), em centavos; só na reserva | [optional] 
**name** | **String** |  | 
**progressBasisPoints** | **int** | Progresso em pontos-base (10000 = 100%), limitado a 10000 | 
**remainingCents** | **int** | Quanto falta para a meta, em centavos (0 quando atingida) | 
**reserveTargetMonths** | **int** | Meses de gastos essenciais que a reserva deve cobrir | [optional] 
**savedCents** | **int** | Soma dos aportes menos as retiradas, em centavos | 
**status** | **String** |  | 
**targetCents** | **int** | Valor da meta em centavos; na reserva de emergência é meses de alvo vezes os gastos essenciais mensais | 
**yieldEstimate** | [**YieldEstimate**](YieldEstimate.md) | Rendimento estimado; só na reserva e quando há taxas do CDI | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


