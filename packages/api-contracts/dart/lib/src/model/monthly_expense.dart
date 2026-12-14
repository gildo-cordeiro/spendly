//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/expense.dart';
import 'package:spendly_api/src/model/installment.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'monthly_expense.g.dart';

/// Despesa com a parcela que vence no mês consultado
///
/// Properties:
/// * [expense] 
/// * [installment] 
@BuiltValue()
abstract class MonthlyExpense implements Built<MonthlyExpense, MonthlyExpenseBuilder> {
  @BuiltValueField(wireName: r'expense')
  Expense get expense;

  @BuiltValueField(wireName: r'installment')
  Installment get installment;

  MonthlyExpense._();

  factory MonthlyExpense([void updates(MonthlyExpenseBuilder b)]) = _$MonthlyExpense;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MonthlyExpenseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MonthlyExpense> get serializer => _$MonthlyExpenseSerializer();
}

class _$MonthlyExpenseSerializer implements PrimitiveSerializer<MonthlyExpense> {
  @override
  final Iterable<Type> types = const [MonthlyExpense, _$MonthlyExpense];

  @override
  final String wireName = r'MonthlyExpense';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MonthlyExpense object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'expense';
    yield serializers.serialize(
      object.expense,
      specifiedType: const FullType(Expense),
    );
    yield r'installment';
    yield serializers.serialize(
      object.installment,
      specifiedType: const FullType(Installment),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MonthlyExpense object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MonthlyExpenseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'expense':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Expense),
          ) as Expense;
          result.expense.replace(valueDes);
          break;
        case r'installment':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Installment),
          ) as Installment;
          result.installment.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MonthlyExpense deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MonthlyExpenseBuilder();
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


