//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/schedule_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'schedule_month.g.dart';

/// ScheduleMonth
///
/// Properties:
/// * [endingCents] - Soma das últimas parcelas do mês, em centavos; é o que deixa de vencer no mês seguinte
/// * [items] - Parcelas do mês, da maior para a menor
/// * [month] 
/// * [pendingCents] - Parte do total ainda não paga, em centavos
/// * [totalCents] - Soma das parcelas de compras parceladas que vencem no mês, em centavos
@BuiltValue()
abstract class ScheduleMonth implements Built<ScheduleMonth, ScheduleMonthBuilder> {
  /// Soma das últimas parcelas do mês, em centavos; é o que deixa de vencer no mês seguinte
  @BuiltValueField(wireName: r'endingCents')
  int get endingCents;

  /// Parcelas do mês, da maior para a menor
  @BuiltValueField(wireName: r'items')
  BuiltList<ScheduleItem> get items;

  @BuiltValueField(wireName: r'month')
  String get month;

  /// Parte do total ainda não paga, em centavos
  @BuiltValueField(wireName: r'pendingCents')
  int get pendingCents;

  /// Soma das parcelas de compras parceladas que vencem no mês, em centavos
  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  ScheduleMonth._();

  factory ScheduleMonth([void updates(ScheduleMonthBuilder b)]) = _$ScheduleMonth;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ScheduleMonthBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ScheduleMonth> get serializer => _$ScheduleMonthSerializer();
}

class _$ScheduleMonthSerializer implements PrimitiveSerializer<ScheduleMonth> {
  @override
  final Iterable<Type> types = const [ScheduleMonth, _$ScheduleMonth];

  @override
  final String wireName = r'ScheduleMonth';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ScheduleMonth object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'endingCents';
    yield serializers.serialize(
      object.endingCents,
      specifiedType: const FullType(int),
    );
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(ScheduleItem)]),
    );
    yield r'month';
    yield serializers.serialize(
      object.month,
      specifiedType: const FullType(String),
    );
    yield r'pendingCents';
    yield serializers.serialize(
      object.pendingCents,
      specifiedType: const FullType(int),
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
    ScheduleMonth object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ScheduleMonthBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'endingCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.endingCents = valueDes;
          break;
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ScheduleItem)]),
          ) as BuiltList<ScheduleItem>;
          result.items.replace(valueDes);
          break;
        case r'month':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.month = valueDes;
          break;
        case r'pendingCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.pendingCents = valueDes;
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
  ScheduleMonth deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ScheduleMonthBuilder();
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


