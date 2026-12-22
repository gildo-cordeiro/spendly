# spendly_api.model.MoveExpenseRequest

## Load the model package
```dart
import 'package:spendly_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**cardId** | **String** | Cartão do perfil de destino. Ausente: usa o de mesmo nome no destino; sem correspondente, a despesa fica sem cartão e as parcelas passam a vencer na data da compra. | [optional] 
**categoryId** | **String** | Categoria de despesa do perfil de destino. Ausente: usa a de mesmo nome no destino e, se não houver, cria uma igual (nome, cor, ícone e grupo 50/30/20). | [optional] 
**targetProfile** | **String** | Perfil de destino; precisa ser diferente do perfil ativo | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


