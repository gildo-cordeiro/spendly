//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:spendly_api/src/model/settlement_person.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'settlement_expense.g.dart';

/// Despesa do casal com a parcela que vence no mês
///
/// Properties:
/// * [amountCents] - Valor da parcela do mês em centavos
/// * [categoryName] 
/// * [date] 
/// * [description] 
/// * [expenseId] 
/// * [paidBy] 
@BuiltValue()
abstract class SettlementExpense implements Built<SettlementExpense, SettlementExpenseBuilder> {
  /// Valor da parcela do mês em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  @BuiltValueField(wireName: r'categoryName')
  String get categoryName;

  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'description')
  String get description;

  @BuiltValueField(wireName: r'expenseId')
  String get expenseId;

  @BuiltValueField(wireName: r'paidBy')
  SettlementPerson get paidBy;

  SettlementExpense._();

  factory SettlementExpense([void updates(SettlementExpenseBuilder b)]) = _$SettlementExpense;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SettlementExpenseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SettlementExpense> get serializer => _$SettlementExpenseSerializer();
}

class _$SettlementExpenseSerializer implements PrimitiveSerializer<SettlementExpense> {
  @override
  final Iterable<Type> types = const [SettlementExpense, _$SettlementExpense];

  @override
  final String wireName = r'SettlementExpense';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SettlementExpense object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
    yield r'categoryName';
    yield serializers.serialize(
      object.categoryName,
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
    yield r'expenseId';
    yield serializers.serialize(
      object.expenseId,
      specifiedType: const FullType(String),
    );
    yield r'paidBy';
    yield serializers.serialize(
      object.paidBy,
      specifiedType: const FullType(SettlementPerson),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SettlementExpense object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SettlementExpenseBuilder result,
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
        case r'categoryName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.categoryName = valueDes;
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
        case r'expenseId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.expenseId = valueDes;
          break;
        case r'paidBy':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SettlementPerson),
          ) as SettlementPerson;
          result.paidBy.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SettlementExpense deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SettlementExpenseBuilder();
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


