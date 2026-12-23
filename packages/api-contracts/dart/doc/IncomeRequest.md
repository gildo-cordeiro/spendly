# spendly_api.model.IncomeRequest

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**amountCents** | **int** | Valor da receita em centavos | 
**categoryId** | **String** | Categoria de receita ativa do mesmo perfil | [optional] 
**date** | [**Date**](Date.md) | Data em que a receita entrou | 
**description** | **String** |  | 
**recurring** | **bool** | Receita fixa, que se repete todo mês; sem o campo, a alteração mantém o que já existe | [optional] 
**recurringScope** | **String** | Só na alteração de uma receita fixa (com recurring verdadeiro): THIS muda apenas este lançamento; THIS_AND_FOLLOWING muda este, a fixa (meses ainda não abertos) e os lançamentos seguintes já gerados. Meses anteriores nunca mudam. Ausente equivale a THIS_AND_FOLLOWING. | [optional] 
**recurringUntil** | **String** | Só com recurring verdadeiro: mês (AAAA-MM) do último lançamento da receita fixa; depois dele a fixa não gera mais lançamentos. Ausente: sem fim. Na alteração com THIS_AND_FOLLOWING, ausente remove o limite. Não pode ser anterior ao mês da data (VALIDATION_FAILED). | [optional] 
**referenceMonth** | **String** | Mês do orçamento a que a receita pertence; sem ele, vale o mês da data | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


