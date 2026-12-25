# spendly_api.model.SettlementSplitRequest

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**customBasisPoints** | **int** | Só em CUSTOM: porcentagem de customUserId em pontos-base, de 1 a 9999 (6000 = 60%) | [optional] 
**customUserId** | **String** | Só em CUSTOM: integrante que recebe a porcentagem de customBasisPoints (VALIDATION_FAILED se não for integrante) | [optional] 
**effectiveFrom** | **String** | Mês (AAAA-MM) em que a regra passa a valer. Os meses anteriores mantêm a regra que tinham; um mês passado recalcula o saldo daquele mês. | 
**mode** | **String** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


