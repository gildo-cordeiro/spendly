# spendly_api.model.MonthlyPlan

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**groups** | [**BuiltList&lt;GroupIndicator&gt;**](GroupIndicator.md) | Necessidades, desejos e poupança, nesta ordem | 
**incomeCents** | **int** | Soma das receitas do mês em centavos; base dos valores planejados | 
**month** | **String** |  | 
**spendingCeilingCents** | **int** | Teto de gastos do mês em centavos: necessidades mais desejos planejados | 
**unclassifiedCents** | **int** | Gasto em categorias sem classificação, fora dos três grupos, em centavos | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


