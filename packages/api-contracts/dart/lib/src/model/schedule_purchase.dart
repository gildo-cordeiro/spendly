//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:spendly_api/src/model/category.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'schedule_purchase.g.dart';

/// SchedulePurchase
///
/// Properties:
/// * [cardId] - Cartão da compra; nulo quando não há
/// * [category] 
/// * [description] 
/// * [expenseId] 
/// * [installmentCents] - Valor da próxima parcela pendente, em centavos
/// * [installmentCount] 
/// * [lastDueDate] - Vencimento da última parcela
/// * [nextDueDate] - Vencimento da próxima parcela pendente
/// * [nextNumber] - Número da próxima parcela pendente
/// * [paidCount] - Parcelas já pagas, contando as anteriores à primeira lançada
/// * [remainingCents] - Soma das parcelas ainda pendentes, em centavos
@BuiltValue()
abstract class SchedulePurchase implements Built<SchedulePurchase, SchedulePurchaseBuilder> {
  /// Cartão da compra; nulo quando não há
  @BuiltValueField(wireName: r'cardId')
  String? get cardId;

  @BuiltValueField(wireName: r'category')
  Category get category;

  @BuiltValueField(wireName: r'description')
  String get description;

  @BuiltValueField(wireName: r'expenseId')
  String get expenseId;

  /// Valor da próxima parcela pendente, em centavos
  @BuiltValueField(wireName: r'installmentCents')
  int get installmentCents;

  @BuiltValueField(wireName: r'installmentCount')
  int get installmentCount;

  /// Vencimento da última parcela
  @BuiltValueField(wireName: r'lastDueDate')
  Date get lastDueDate;

  /// Vencimento da próxima parcela pendente
  @BuiltValueField(wireName: r'nextDueDate')
  Date get nextDueDate;

  /// Número da próxima parcela pendente
  @BuiltValueField(wireName: r'nextNumber')
  int get nextNumber;

  /// Parcelas já pagas, contando as anteriores à primeira lançada
  @BuiltValueField(wireName: r'paidCount')
  int get paidCount;

  /// Soma das parcelas ainda pendentes, em centavos
  @BuiltValueField(wireName: r'remainingCents')
  int get remainingCents;

  SchedulePurchase._();

  factory SchedulePurchase([void updates(SchedulePurchaseBuilder b)]) = _$SchedulePurchase;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SchedulePurchaseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SchedulePurchase> get serializer => _$SchedulePurchaseSerializer();
}

class _$SchedulePurchaseSerializer implements PrimitiveSerializer<SchedulePurchase> {
  @override
  final Iterable<Type> types = const [SchedulePurchase, _$SchedulePurchase];

  @override
  final String wireName = r'SchedulePurchase';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SchedulePurchase object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.cardId != null) {
      yield r'cardId';
      yield serializers.serialize(
        object.cardId,
        specifiedType: const FullType(String),
      );
    }
    yield r'category';
    yield serializers.serialize(
      object.category,
      specifiedType: const FullType(Category),
    );
    yield r'description';
    yield serializers.serialize(
      object.description,
      specifiedType: const FullType(String),
    );
    yield r'expenseId';
    yield serializers.serialize(
      object.expenseId,
      specifiedType: const FullType(String),
    );
    yield r'installmentCents';
    yield serializers.serialize(
      object.installmentCents,
      specifiedType: const FullType(int),
    );
    yield r'installmentCount';
    yield serializers.serialize(
      object.installmentCount,
      specifiedType: const FullType(int),
    );
    yield r'lastDueDate';
    yield serializers.serialize(
      object.lastDueDate,
      specifiedType: const FullType(Date),
    );
    yield r'nextDueDate';
    yield serializers.serialize(
      object.nextDueDate,
      specifiedType: const FullType(Date),
    );
    yield r'nextNumber';
    yield serializers.serialize(
      object.nextNumber,
      specifiedType: const FullType(int),
    );
    yield r'paidCount';
    yield serializers.serialize(
      object.paidCount,
      specifiedType: const FullType(int),
    );
    yield r'remainingCents';
    yield serializers.serialize(
      object.remainingCents,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SchedulePurchase object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SchedulePurchaseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'cardId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.cardId = valueDes;
          break;
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Category),
          ) as Category;
          result.category.replace(valueDes);
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.description = valueDes;
          break;
        case r'expenseId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.expenseId = valueDes;
          break;
        case r'installmentCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.installmentCents = valueDes;
          break;
        case r'installmentCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.installmentCount = valueDes;
          break;
        case r'lastDueDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.lastDueDate = valueDes;
          break;
        case r'nextDueDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.nextDueDate = valueDes;
          break;
        case r'nextNumber':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.nextNumber = valueDes;
          break;
        case r'paidCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.paidCount = valueDes;
          break;
        case r'remainingCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.remainingCents = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SchedulePurchase deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SchedulePurchaseBuilder();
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


