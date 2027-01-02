# spendly_api.model.MonthEndForecast

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**balanceCents** | **int** | Saldo previsto no fim do mês: receitas menos gasto e o que ainda vence; negativo se faltar | 
**dailyTotals** | [**BuiltList&lt;ForecastDayTotal&gt;**](ForecastDayTotal.md) | Total do que vence em cada dia, em ordem de data | 
**incomeCents** | **int** | Receitas do mês, em centavos | 
**overdueCents** | **int** | Parcelas deste mês vencidas antes de hoje e ainda não pagas, em centavos; zero em outros meses. Já estão dentro de spentCents, então o saldo previsto não muda: é só informativo | 
**periods** | [**BuiltList&lt;ForecastPeriod&gt;**](ForecastPeriod.md) | O que ainda vence, cortado pelo primeiro dia de salário do mês (antes, no dia e depois); períodos sem lançamento não aparecem. Se o salário já passou, um período só até o fim do mês | 
**shares** | [**ForecastShares**](ForecastShares.md) |  | 
**spentCents** | **int** | Parcelas do mês já pagas ou vencidas até hoje, em centavos | 
**transfersCents** | **int** | Transferências líquidas do mês para metas, em centavos | 
**upcoming** | [**BuiltList&lt;ForecastItem&gt;**](ForecastItem.md) | O que ainda vence no mês, em ordem de data | 
**upcomingFixedCents** | **int** | Despesas fixas pendentes que ainda vencem no mês, em centavos | 
**upcomingInstallmentsCents** | **int** | Parcelas pendentes que ainda vencem no mês, exceto as de despesas fixas, em centavos | 
**upcomingTotalCents** | **int** | Soma do que ainda vence no mês, em centavos | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


