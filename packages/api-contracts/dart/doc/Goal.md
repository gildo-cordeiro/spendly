# spendly_api.model.Goal

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**archived** | **bool** |  | 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**deadline** | [**Date**](Date.md) |  | [optional] 
**id** | **String** |  | 
**name** | **String** |  | 
**progressBasisPoints** | **int** | Progresso em pontos-base (10000 = 100%), limitado a 10000 | 
**remainingCents** | **int** | Quanto falta para a meta, em centavos (0 quando atingida) | 
**savedCents** | **int** | Soma dos aportes, em centavos | 
**status** | **String** |  | 
**targetCents** | **int** | Valor da meta em centavos | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


