//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/recurring_commitment.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'next_month_recurring.g.dart';

/// NextMonthRecurring
///
/// Properties:
/// * [items] 
/// * [totalCents] - Soma das despesas fixas ativas previstas para o mês seguinte, em centavos
@BuiltValue()
abstract class NextMonthRecurring implements Built<NextMonthRecurring, NextMonthRecurringBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<RecurringCommitment> get items;

  /// Soma das despesas fixas ativas previstas para o mês seguinte, em centavos
  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  NextMonthRecurring._();

  factory NextMonthRecurring([void updates(NextMonthRecurringBuilder b)]) = _$NextMonthRecurring;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NextMonthRecurringBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NextMonthRecurring> get serializer => _$NextMonthRecurringSerializer();
}

class _$NextMonthRecurringSerializer implements PrimitiveSerializer<NextMonthRecurring> {
  @override
  final Iterable<Type> types = const [NextMonthRecurring, _$NextMonthRecurring];

  @override
  final String wireName = r'NextMonthRecurring';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NextMonthRecurring object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(RecurringCommitment)]),
    );
    yield r'totalCents';
    yield serializers.serialize(
      object.totalCents,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    NextMonthRecurring object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required NextMonthRecurringBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(RecurringCommitment)]),
          ) as BuiltList<RecurringCommitment>;
          result.items.replace(valueDes);
          break;
        case r'totalCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.totalCents = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NextMonthRecurring deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NextMonthRecurringBuilder();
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


