# spendly_api.model.MonthlySummary

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**availableBalanceCents** | **int** | Receitas do mês menos despesas e transferências para metas, em centavos, sem somar meses anteriores; negativo quando as despesas passam das receitas; nulo quando o controle de receitas está desligado | [optional] 
**budget** | [**BudgetStatus**](BudgetStatus.md) | Teto de gastos do mês (necessidades mais desejos do 50/30/20 sobre as receitas do mês) com saldo e percentual usado; nulo quando o mês não tem receitas | [optional] 
**byBudgetGroup** | [**BuiltList&lt;BudgetGroupShare&gt;**](BudgetGroupShare.md) | Os quatro grupos do 50/30/20, sempre presentes | 
**byCategory** | [**BuiltList&lt;CategoryShare&gt;**](CategoryShare.md) | Categorias com gasto no mês, da maior para a menor | 
**byRegistrant** | [**BuiltList&lt;RegistrantShare&gt;**](RegistrantShare.md) | Quanto cada pessoa registrou no mês, da maior para a menor; cada despesa conta uma vez | 
**committedCents** | **int** | Parcelas pendentes mais despesas fixas do mês seguinte, em centavos; é previsão, não saldo | 
**forecast** | [**MonthEndForecast**](MonthEndForecast.md) | Previsão de fechamento do mês com o que já está lançado; compras novas ainda vão reduzir o saldo | 
**incomeCents** | **int** | Soma das receitas cujo mês de referência é o do resumo, em centavos; nulo quando o controle de receitas está desligado | [optional] 
**month** | **String** |  | 
**nextMonth** | **String** |  | 
**nextMonthInstallments** | [**NextMonthInstallments**](NextMonthInstallments.md) | Parcelas pendentes de compras parceladas que vencem no mês seguinte ao do resumo | 
**nextMonthRecurring** | [**NextMonthRecurring**](NextMonthRecurring.md) | Despesas fixas ativas previstas para o mês seguinte, pelo valor integral | 
**paidCents** | **int** | Parte do total já marcada como paga, em centavos | 
**pendingCents** | **int** | Parte do total ainda pendente, em centavos | 
**previousMonth** | **String** |  | 
**spendable** | [**Spendable**](Spendable.md) | Quanto pode gastar até o próximo salário; só no perfil Casal, no mês corrente e depois de informado o saldo da conta | [optional] 
**spendableSetupPending** | **bool** | Verdadeiro quando o Casal, no mês corrente, ainda não informou o saldo da conta | 
**totalCents** | **int** | Soma das parcelas que vencem no mês, em centavos | 
**transfersCents** | **int** | Transferências líquidas do mês para metas, em centavos: positivo é guardado, negativo é retirado. Mexem no saldo, mas não são despesa nem receita | 
**upcomingInstallments** | [**BuiltList&lt;UpcomingInstallment&gt;**](UpcomingInstallment.md) | Até 10 parcelas pendentes de compras parceladas que vencem depois do mês | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


