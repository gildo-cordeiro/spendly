# spendly_api.model.YieldEstimate

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**cdiAnnualBasisPoints** | **int** | CDI anualizado em pontos-base (1365 = 13,65% ao ano), pela última taxa diária | 
**cdiPercent** | **int** | Percentual do CDI usado | 
**grossCents** | **int** | Rendimento bruto estimado, em centavos | 
**iofCents** | **int** | IOF provisionado, em centavos | 
**irCents** | **int** | IR provisionado, em centavos | 
**netCents** | **int** | Rendimento líquido estimado, em centavos | 
**ratesUpTo** | [**Date**](Date.md) | Última data com taxa publicada pelo Banco Central | 
**sinceDate** | [**Date**](Date.md) | Data do último ajuste ao saldo real (ou do primeiro depósito) | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


