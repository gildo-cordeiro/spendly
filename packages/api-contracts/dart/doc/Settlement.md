# spendly_api.model.Settlement

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**creditor** | [**SettlementPerson**](SettlementPerson.md) |  | [optional] 
**debtor** | [**SettlementPerson**](SettlementPerson.md) |  | [optional] 
**enabled** | **bool** | Falso quando o casal desligou o acerto; nesse caso members e expenses vêm vazios | 
**expenses** | [**BuiltList&lt;SettlementExpense&gt;**](SettlementExpense.md) |  | 
**members** | [**BuiltList&lt;SettlementMember&gt;**](SettlementMember.md) | Os dois integrantes com o saldo de cada um; vazio com o acerto desligado ou com só um integrante | 
**month** | **String** |  | 
**owedCents** | **int** | Quanto o devedor ainda deve ao credor, em centavos; zero quando está tudo acertado | 
**payments** | [**BuiltList&lt;SettlementPayment&gt;**](SettlementPayment.md) | Acertos registrados, do mais recente ao mais antigo, de todos os meses | 
**people** | [**BuiltList&lt;SettlementPerson&gt;**](SettlementPerson.md) | Integrantes atuais da conta compartilhada | 
**rule** | [**SettlementRule**](SettlementRule.md) |  | 
**totalCents** | **int** | Total das despesas do casal no mês, em centavos | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


