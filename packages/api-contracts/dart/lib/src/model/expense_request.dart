//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'expense_request.g.dart';

/// ExpenseRequest
///
/// Properties:
/// * [amountCents] - Valor em centavos; total da compra ou de cada parcela, conforme amountType
/// * [amountType] - O que amountCents representa: TOTAL (padrão, valor da compra inteira) ou INSTALLMENT (valor de cada parcela; a API guarda o total como parcela × installmentCount e as parcelas saem todas iguais). O total não pode passar do limite do valor (VALIDATION_FAILED).
/// * [cardId] - Cartão de crédito da compra; só vale com paymentMethod CREDIT (INVALID_CARD). Numa despesa fixa, as ocorrências dos meses seguintes usam o mesmo cartão. Com cartão, a 1ª parcela vence no vencimento da fatura em que a compra entra e as demais nos vencimentos seguintes. Sem cartão, a 1ª vence na data da compra.
/// * [categoryId] 
/// * [date] - Data da compra
/// * [description] 
/// * [firstInstallmentNumber] - Número da parcela em que a compra está ao ser registrada; ausente equivale a 1. Só as parcelas dessa em diante são lançadas (as anteriores já foram pagas fora do app) e a data informada é a da parcela atual, não a da compra original. Não pode passar de installmentCount (INVALID_INSTALLMENTS). O valor continua sendo o total da compra.
/// * [installmentCount] - Número de parcelas; 1 é compra à vista. A 1ª vence na data da compra e as demais nos meses seguintes; o resto da divisão em centavos fica na 1ª. Com firstInstallmentNumber maior que 1, a data e o vencimento valem para a parcela atual.
/// * [note] - Observação livre sobre a despesa. Ausente mantém a observação atual; vazia remove. Numa despesa fixa, vale para os lançamentos dos meses seguintes.
/// * [paid] - Só na criação: se a despesa já foi paga. Ausente: entra paga com Pix, débito, dinheiro ou outros e fica pendente no crédito e em despesa fixa. Parcelas com vencimento futuro ficam pendentes. No crédito, verdadeiro dá VALIDATION_FAILED, porque quem paga é a fatura. Ignorado na alteração.
/// * [paidBy] - Quem pagou a despesa, para o acerto de contas do casal. Só vale no perfil Casal e precisa ser um dos dois integrantes (INVALID_PAYER). Ausente: na criação é quem registra e na alteração mantém o atual.
/// * [paymentMethod] - Forma de pagamento: crédito, débito, PIX, dinheiro ou outros
/// * [recurring] - Despesa fixa: repete todo mês, sem parcelas. A API gera o lançamento de cada mês e usa a fixa na previsão de compromissos do Resumo. Ausente: na criação equivale a falso e na alteração mantém o estado atual.
/// * [recurringScope] - Só na alteração de uma despesa fixa (com recurring verdadeiro): THIS muda apenas este lançamento; THIS_AND_FOLLOWING muda este, a fixa (meses ainda não abertos) e os lançamentos seguintes já gerados sem parcela paga. Meses anteriores nunca mudam. Ausente equivale a THIS_AND_FOLLOWING.
/// * [recurringUntil] - Só com recurring verdadeiro: mês (AAAA-MM) da última cobrança da despesa fixa; depois dele a fixa não gera mais lançamentos nem entra na previsão. Ausente: sem fim. Na alteração com THIS_AND_FOLLOWING, ausente remove o limite. Não pode ser anterior ao mês da data (VALIDATION_FAILED).
@BuiltValue()
abstract class ExpenseRequest implements Built<ExpenseRequest, ExpenseRequestBuilder> {
  /// Valor em centavos; total da compra ou de cada parcela, conforme amountType
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  /// O que amountCents representa: TOTAL (padrão, valor da compra inteira) ou INSTALLMENT (valor de cada parcela; a API guarda o total como parcela × installmentCount e as parcelas saem todas iguais). O total não pode passar do limite do valor (VALIDATION_FAILED).
  @BuiltValueField(wireName: r'amountType')
  ExpenseRequestAmountTypeEnum? get amountType;
  // enum amountTypeEnum {  TOTAL,  INSTALLMENT,  };

  /// Cartão de crédito da compra; só vale com paymentMethod CREDIT (INVALID_CARD). Numa despesa fixa, as ocorrências dos meses seguintes usam o mesmo cartão. Com cartão, a 1ª parcela vence no vencimento da fatura em que a compra entra e as demais nos vencimentos seguintes. Sem cartão, a 1ª vence na data da compra.
  @BuiltValueField(wireName: r'cardId')
  String? get cardId;

  @BuiltValueField(wireName: r'categoryId')
  String get categoryId;

  /// Data da compra
  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'description')
  String get description;

  /// Número da parcela em que a compra está ao ser registrada; ausente equivale a 1. Só as parcelas dessa em diante são lançadas (as anteriores já foram pagas fora do app) e a data informada é a da parcela atual, não a da compra original. Não pode passar de installmentCount (INVALID_INSTALLMENTS). O valor continua sendo o total da compra.
  @BuiltValueField(wireName: r'firstInstallmentNumber')
  int? get firstInstallmentNumber;

  /// Número de parcelas; 1 é compra à vista. A 1ª vence na data da compra e as demais nos meses seguintes; o resto da divisão em centavos fica na 1ª. Com firstInstallmentNumber maior que 1, a data e o vencimento valem para a parcela atual.
  @BuiltValueField(wireName: r'installmentCount')
  int get installmentCount;

  /// Observação livre sobre a despesa. Ausente mantém a observação atual; vazia remove. Numa despesa fixa, vale para os lançamentos dos meses seguintes.
  @BuiltValueField(wireName: r'note')
  String? get note;

  /// Só na criação: se a despesa já foi paga. Ausente: entra paga com Pix, débito, dinheiro ou outros e fica pendente no crédito e em despesa fixa. Parcelas com vencimento futuro ficam pendentes. No crédito, verdadeiro dá VALIDATION_FAILED, porque quem paga é a fatura. Ignorado na alteração.
  @BuiltValueField(wireName: r'paid')
  bool? get paid;

  /// Quem pagou a despesa, para o acerto de contas do casal. Só vale no perfil Casal e precisa ser um dos dois integrantes (INVALID_PAYER). Ausente: na criação é quem registra e na alteração mantém o atual.
  @BuiltValueField(wireName: r'paidBy')
  String? get paidBy;

  /// Forma de pagamento: crédito, débito, PIX, dinheiro ou outros
  @BuiltValueField(wireName: r'paymentMethod')
  ExpenseRequestPaymentMethodEnum get paymentMethod;
  // enum paymentMethodEnum {  CREDIT,  DEBIT,  PIX,  CASH,  OTHER,  };

  /// Despesa fixa: repete todo mês, sem parcelas. A API gera o lançamento de cada mês e usa a fixa na previsão de compromissos do Resumo. Ausente: na criação equivale a falso e na alteração mantém o estado atual.
  @BuiltValueField(wireName: r'recurring')
  bool? get recurring;

  /// Só na alteração de uma despesa fixa (com recurring verdadeiro): THIS muda apenas este lançamento; THIS_AND_FOLLOWING muda este, a fixa (meses ainda não abertos) e os lançamentos seguintes já gerados sem parcela paga. Meses anteriores nunca mudam. Ausente equivale a THIS_AND_FOLLOWING.
  @BuiltValueField(wireName: r'recurringScope')
  ExpenseRequestRecurringScopeEnum? get recurringScope;
  // enum recurringScopeEnum {  THIS,  THIS_AND_FOLLOWING,  };

  /// Só com recurring verdadeiro: mês (AAAA-MM) da última cobrança da despesa fixa; depois dele a fixa não gera mais lançamentos nem entra na previsão. Ausente: sem fim. Na alteração com THIS_AND_FOLLOWING, ausente remove o limite. Não pode ser anterior ao mês da data (VALIDATION_FAILED).
  @BuiltValueField(wireName: r'recurringUntil')
  String? get recurringUntil;

  ExpenseRequest._();

  factory ExpenseRequest([void updates(ExpenseRequestBuilder b)]) = _$ExpenseRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ExpenseRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ExpenseRequest> get serializer => _$ExpenseRequestSerializer();
}

class _$ExpenseRequestSerializer implements PrimitiveSerializer<ExpenseRequest> {
  @override
  final Iterable<Type> types = const [ExpenseRequest, _$ExpenseRequest];

  @override
  final String wireName = r'ExpenseRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ExpenseRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
    if (object.amountType != null) {
      yield r'amountType';
      yield serializers.serialize(
        object.amountType,
        specifiedType: const FullType(ExpenseRequestAmountTypeEnum),
      );
    }
    if (object.cardId != null) {
      yield r'cardId';
      yield serializers.serialize(
        object.cardId,
        specifiedType: const FullType(String),
      );
    }
    yield r'categoryId';
    yield serializers.serialize(
      object.categoryId,
      specifiedType: const FullType(String),
    );
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(Date),
    );
    yield r'description';
    yield serializers.serialize(
      object.description,
      specifiedType: const FullType(String),
    );
    if (object.firstInstallmentNumber != null) {
      yield r'firstInstallmentNumber';
      yield serializers.serialize(
        object.firstInstallmentNumber,
        specifiedType: const FullType(int),
      );
    }
    yield r'installmentCount';
    yield serializers.serialize(
      object.installmentCount,
      specifiedType: const FullType(int),
    );
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType(String),
      );
    }
    if (object.paid != null) {
      yield r'paid';
      yield serializers.serialize(
        object.paid,
        specifiedType: const FullType(bool),
      );
    }
    if (object.paidBy != null) {
      yield r'paidBy';
      yield serializers.serialize(
        object.paidBy,
        specifiedType: const FullType(String),
      );
    }
    yield r'paymentMethod';
    yield serializers.serialize(
      object.paymentMethod,
      specifiedType: const FullType(ExpenseRequestPaymentMethodEnum),
    );
    if (object.recurring != null) {
      yield r'recurring';
      yield serializers.serialize(
        object.recurring,
        specifiedType: const FullType(bool),
      );
    }
    if (object.recurringScope != null) {
      yield r'recurringScope';
      yield serializers.serialize(
        object.recurringScope,
        specifiedType: const FullType(ExpenseRequestRecurringScopeEnum),
      );
    }
    if (object.recurringUntil != null) {
      yield r'recurringUntil';
      yield serializers.serialize(
        object.recurringUntil,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ExpenseRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ExpenseRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'amountCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountCents = valueDes;
          break;
        case r'amountType':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ExpenseRequestAmountTypeEnum),
          ) as ExpenseRequestAmountTypeEnum?;
          if (valueDes == null) continue;
          result.amountType = valueDes;
          break;
        case r'cardId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.cardId = valueDes;
          break;
        case r'categoryId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.categoryId = valueDes;
          break;
        case r'date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.date = valueDes;
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.description = valueDes;
          break;
        case r'firstInstallmentNumber':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.firstInstallmentNumber = valueDes;
          break;
        case r'installmentCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.installmentCount = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'paid':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.paid = valueDes;
          break;
        case r'paidBy':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.paidBy = valueDes;
          break;
        case r'paymentMethod':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ExpenseRequestPaymentMethodEnum),
          ) as ExpenseRequestPaymentMethodEnum;
          result.paymentMethod = valueDes;
          break;
        case r'recurring':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.recurring = valueDes;
          break;
        case r'recurringScope':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ExpenseRequestRecurringScopeEnum),
          ) as ExpenseRequestRecurringScopeEnum?;
          if (valueDes == null) continue;
          result.recurringScope = valueDes;
          break;
        case r'recurringUntil':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.recurringUntil = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ExpenseRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ExpenseRequestBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


/// O que amountCents representa: TOTAL (padrão, valor da compra inteira) ou INSTALLMENT (valor de cada parcela; a API guarda o total como parcela × installmentCount e as parcelas saem todas iguais). O total não pode passar do limite do valor (VALIDATION_FAILED).
class ExpenseRequestAmountTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'TOTAL')
  static const ExpenseRequestAmountTypeEnum TOTAL = _$expenseRequestAmountTypeEnum_TOTAL;
  @BuiltValueEnumConst(wireName: r'INSTALLMENT')
  static const ExpenseRequestAmountTypeEnum INSTALLMENT = _$expenseRequestAmountTypeEnum_INSTALLMENT;

  static Serializer<ExpenseRequestAmountTypeEnum> get serializer => _$expenseRequestAmountTypeEnumSerializer;

  const ExpenseRequestAmountTypeEnum._(String name): super(name);

  static BuiltSet<ExpenseRequestAmountTypeEnum> get values => _$expenseRequestAmountTypeEnumValues;
  static ExpenseRequestAmountTypeEnum valueOf(String name) => _$expenseRequestAmountTypeEnumValueOf(name);
}

/// Forma de pagamento: crédito, débito, PIX, dinheiro ou outros
class ExpenseRequestPaymentMethodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'CREDIT')
  static const ExpenseRequestPaymentMethodEnum CREDIT = _$expenseRequestPaymentMethodEnum_CREDIT;
  @BuiltValueEnumConst(wireName: r'DEBIT')
  static const ExpenseRequestPaymentMethodEnum DEBIT = _$expenseRequestPaymentMethodEnum_DEBIT;
  @BuiltValueEnumConst(wireName: r'PIX')
  static const ExpenseRequestPaymentMethodEnum PIX = _$expenseRequestPaymentMethodEnum_PIX;
  @BuiltValueEnumConst(wireName: r'CASH')
  static const ExpenseRequestPaymentMethodEnum CASH = _$expenseRequestPaymentMethodEnum_CASH;
  @BuiltValueEnumConst(wireName: r'OTHER')
  static const ExpenseRequestPaymentMethodEnum OTHER = _$expenseRequestPaymentMethodEnum_OTHER;

  static Serializer<ExpenseRequestPaymentMethodEnum> get serializer => _$expenseRequestPaymentMethodEnumSerializer;

  const ExpenseRequestPaymentMethodEnum._(String name): super(name);

  static BuiltSet<ExpenseRequestPaymentMethodEnum> get values => _$expenseRequestPaymentMethodEnumValues;
  static ExpenseRequestPaymentMethodEnum valueOf(String name) => _$expenseRequestPaymentMethodEnumValueOf(name);
}

/// Só na alteração de uma despesa fixa (com recurring verdadeiro): THIS muda apenas este lançamento; THIS_AND_FOLLOWING muda este, a fixa (meses ainda não abertos) e os lançamentos seguintes já gerados sem parcela paga. Meses anteriores nunca mudam. Ausente equivale a THIS_AND_FOLLOWING.
class ExpenseRequestRecurringScopeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'THIS')
  static const ExpenseRequestRecurringScopeEnum THIS = _$expenseRequestRecurringScopeEnum_THIS;
  @BuiltValueEnumConst(wireName: r'THIS_AND_FOLLOWING')
  static const ExpenseRequestRecurringScopeEnum THIS_AND_FOLLOWING = _$expenseRequestRecurringScopeEnum_THIS_AND_FOLLOWING;

  static Serializer<ExpenseRequestRecurringScopeEnum> get serializer => _$expenseRequestRecurringScopeEnumSerializer;

  const ExpenseRequestRecurringScopeEnum._(String name): super(name);

  static BuiltSet<ExpenseRequestRecurringScopeEnum> get values => _$expenseRequestRecurringScopeEnumValues;
  static ExpenseRequestRecurringScopeEnum valueOf(String name) => _$expenseRequestRecurringScopeEnumValueOf(name);
}

