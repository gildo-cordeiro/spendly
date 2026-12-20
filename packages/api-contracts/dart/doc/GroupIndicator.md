# spendly_api.model.GroupIndicator

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**basisPoints** | **int** | Percentual do grupo em pontos-base (10000 = 100%) | 
**budgetGroup** | **String** | Grupo do método 50/30/20: necessidades, desejos, poupança ou ainda sem classificação | 
**plannedCents** | **int** | Valor planejado em centavos; o resto da divisão fica nas necessidades | 
**remainingCents** | **int** | Planejado menos usado em centavos; negativo quando estourou | 
**status** | **String** | ON_TRACK até 80% usado, NEAR_LIMIT de 80% a 100%, EXCEEDED acima do planejado | 
**usedBasisPoints** | **int** | Parte do planejado usada em pontos-base (10000 = 100%); 0 se o planejado é zero | 
**usedCents** | **int** | Gasto do grupo no mês em centavos, só parcelas que vencem no mês | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


