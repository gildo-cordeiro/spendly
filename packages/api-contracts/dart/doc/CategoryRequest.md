# spendly_api.model.CategoryRequest

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**budgetGroup** | **String** | Grupo 50/30/20; obrigatório em categorias de despesa e ignorado nas de receita | [optional] 
**color** | **String** |  | 
**icon** | **String** | Nome de um ícone do Material Symbols, como home ou restaurant | 
**kind** | **String** | Tipo da categoria; sem ele, é de despesa. Não muda depois de criada | [optional] 
**monthlyLimitCents** | **int** | Limite de gasto mensal em centavos, só em categoria de despesa. Na criação, ausente ou 0 deixa sem limite; na edição, ausente mantém o limite atual e 0 o remove | [optional] 
**name** | **String** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


