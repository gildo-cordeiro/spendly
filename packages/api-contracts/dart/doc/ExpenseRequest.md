# spendly_api.model.ExpenseRequest

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**amountCents** | **int** | Valor em centavos; total da compra ou de cada parcela, conforme amountType | 
**amountType** | **String** | O que amountCents representa: TOTAL (padrão, valor da compra inteira) ou INSTALLMENT (valor de cada parcela; a API guarda o total como parcela × installmentCount e as parcelas saem todas iguais). O total não pode passar do limite do valor (VALIDATION_FAILED). | [optional] 
**cardId** | **String** | Cartão de crédito da compra; só vale com paymentMethod CREDIT (INVALID_CARD). Numa despesa fixa, as ocorrências dos meses seguintes usam o mesmo cartão. Com cartão, a 1ª parcela vence no vencimento da fatura em que a compra entra e as demais nos vencimentos seguintes. Sem cartão, a 1ª vence na data da compra. | [optional] 
**categoryId** | **String** |  | 
**date** | [**Date**](Date.md) | Data da compra | 
**description** | **String** |  | 
**firstInstallmentNumber** | **int** | Número da parcela em que a compra está ao ser registrada; ausente equivale a 1. Só as parcelas dessa em diante são lançadas (as anteriores já foram pagas fora do app) e a data informada é a da parcela atual, não a da compra original. Não pode passar de installmentCount (INVALID_INSTALLMENTS). O valor continua sendo o total da compra. | [optional] 
**installmentCount** | **int** | Número de parcelas; 1 é compra à vista. A 1ª vence na data da compra e as demais nos meses seguintes; o resto da divisão em centavos fica na 1ª. Com firstInstallmentNumber maior que 1, a data e o vencimento valem para a parcela atual. | 
**note** | **String** | Observação livre sobre a despesa. Ausente mantém a observação atual; vazia remove. Numa despesa fixa, vale para os lançamentos dos meses seguintes. | [optional] 
**paid** | **bool** | Só na criação: se a despesa já foi paga. Ausente: entra paga com Pix, débito, dinheiro ou outros e fica pendente no crédito e em despesa fixa. Parcelas com vencimento futuro ficam pendentes. No crédito, verdadeiro dá VALIDATION_FAILED, porque quem paga é a fatura. Ignorado na alteração. | [optional] 
**paidBy** | **String** | Quem pagou a despesa, para o acerto de contas do casal. Só vale no perfil Casal e precisa ser um dos dois integrantes (INVALID_PAYER). Ausente: na criação é quem registra e na alteração mantém o atual. | [optional] 
**paymentMethod** | **String** | Forma de pagamento: crédito, débito, PIX, dinheiro ou outros | 
**recurring** | **bool** | Despesa fixa: repete todo mês, sem parcelas. A API gera o lançamento de cada mês e usa a fixa na previsão de compromissos do Resumo. Ausente: na criação equivale a falso e na alteração mantém o estado atual. | [optional] 
**recurringScope** | **String** | Só na alteração de uma despesa fixa (com recurring verdadeiro): THIS muda apenas este lançamento; THIS_AND_FOLLOWING muda este, a fixa (meses ainda não abertos) e os lançamentos seguintes já gerados sem parcela paga. Meses anteriores nunca mudam. Ausente equivale a THIS_AND_FOLLOWING. | [optional] 
**recurringUntil** | **String** | Só com recurring verdadeiro: mês (AAAA-MM) da última cobrança da despesa fixa; depois dele a fixa não gera mais lançamentos nem entra na previsão. Ausente: sem fim. Na alteração com THIS_AND_FOLLOWING, ausente remove o limite. Não pode ser anterior ao mês da data (VALIDATION_FAILED). | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


