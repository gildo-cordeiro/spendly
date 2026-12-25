# spendly_api.model.SettlementRule

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**customBasisPoints** | **int** | Só em CUSTOM: porcentagem de customUserId em pontos-base (6000 = 60%); o outro fica com o resto | [optional] 
**customUserId** | **String** | Só em CUSTOM: integrante que recebe a porcentagem informada | [optional] 
**effectiveFrom** | **String** | Mês (AAAA-MM) em que a regra passou a valer; ausente quando vale a divisão padrão 50/50 | [optional] 
**mode** | **String** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


