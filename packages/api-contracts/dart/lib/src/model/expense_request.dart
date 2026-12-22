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
/// * [amountCents] - Valor total da compra em centavos
/// * [cardId] - Cartão de crédito da compra; só vale com paymentMethod CREDIT e sem recurring (INVALID_CARD). Com cartão, a 1ª parcela vence no vencimento da fatura em que a compra entra e as demais nos vencimentos seguintes. Sem cartão, a 1ª vence na data da compra.
/// * [categoryId] 
/// * [date] - Data da compra
/// * [description] 
/// * [installmentCount] - Número de parcelas; 1 é compra à vista. A 1ª vence na data da compra e as demais nos meses seguintes; o resto da divisão em centavos fica na 1ª.
/// * [paymentMethod] - Forma de pagamento: crédito, débito, PIX, dinheiro ou outros
/// * [recurring] - Despesa fixa: repete todo mês, sem parcelas. A API gera o lançamento de cada mês e usa a fixa na previsão de compromissos do Resumo. Ausente: na criação equivale a falso e na alteração mantém o estado atual.
/// * [recurringScope] - Só na alteração de uma despesa fixa (com recurring verdadeiro): THIS muda apenas este lançamento; THIS_AND_FOLLOWING muda este, a fixa (meses ainda não abertos) e os lançamentos seguintes já gerados sem parcela paga. Meses anteriores nunca mudam. Ausente equivale a THIS_AND_FOLLOWING.
@BuiltValue()
abstract class ExpenseRequest implements Built<ExpenseRequest, ExpenseRequestBuilder> {
  /// Valor total da compra em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  /// Cartão de crédito da compra; só vale com paymentMethod CREDIT e sem recurring (INVALID_CARD). Com cartão, a 1ª parcela vence no vencimento da fatura em que a compra entra e as demais nos vencimentos seguintes. Sem cartão, a 1ª vence na data da compra.
  @BuiltValueField(wireName: r'cardId')
  String? get cardId;

  @BuiltValueField(wireName: r'categoryId')
  String get categoryId;

  /// Data da compra
  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'description')
  String get description;

  /// Número de parcelas; 1 é compra à vista. A 1ª vence na data da compra e as demais nos meses seguintes; o resto da divisão em centavos fica na 1ª.
  @BuiltValueField(wireName: r'installmentCount')
  int get installmentCount;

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
    yield r'installmentCount';
    yield serializers.serialize(
      object.installmentCount,
      specifiedType: const FullType(int),
    );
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
        case r'installmentCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.installmentCount = valueDes;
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

