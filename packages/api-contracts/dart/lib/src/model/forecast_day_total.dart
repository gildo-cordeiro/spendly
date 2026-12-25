//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'forecast_day_total.g.dart';

/// ForecastDayTotal
///
/// Properties:
/// * [date] 
/// * [totalCents] - Em centavos
@BuiltValue()
abstract class ForecastDayTotal implements Built<ForecastDayTotal, ForecastDayTotalBuilder> {
  @BuiltValueField(wireName: r'date')
  Date get date;

  /// Em centavos
  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  ForecastDayTotal._();

  factory ForecastDayTotal([void updates(ForecastDayTotalBuilder b)]) = _$ForecastDayTotal;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ForecastDayTotalBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ForecastDayTotal> get serializer => _$ForecastDayTotalSerializer();
}

class _$ForecastDayTotalSerializer implements PrimitiveSerializer<ForecastDayTotal> {
  @override
  final Iterable<Type> types = const [ForecastDayTotal, _$ForecastDayTotal];

  @override
  final String wireName = r'ForecastDayTotal';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ForecastDayTotal object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(Date),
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
    ForecastDayTotal object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ForecastDayTotalBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.date = valueDes;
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
  ForecastDayTotal deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ForecastDayTotalBuilder();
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


