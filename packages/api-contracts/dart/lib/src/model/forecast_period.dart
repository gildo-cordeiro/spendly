//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'forecast_period.g.dart';

/// ForecastPeriod
///
/// Properties:
/// * [end] 
/// * [kind] 
/// * [start] 
/// * [totalCents] - Em centavos
@BuiltValue()
abstract class ForecastPeriod implements Built<ForecastPeriod, ForecastPeriodBuilder> {
  @BuiltValueField(wireName: r'end')
  Date get end;

  @BuiltValueField(wireName: r'kind')
  ForecastPeriodKindEnum get kind;
  // enum kindEnum {  BEFORE_SALARY,  SALARY_DAY,  AFTER_SALARY,  REST_OF_MONTH,  };

  @BuiltValueField(wireName: r'start')
  Date get start;

  /// Em centavos
  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  ForecastPeriod._();

  factory ForecastPeriod([void updates(ForecastPeriodBuilder b)]) = _$ForecastPeriod;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ForecastPeriodBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ForecastPeriod> get serializer => _$ForecastPeriodSerializer();
}

class _$ForecastPeriodSerializer implements PrimitiveSerializer<ForecastPeriod> {
  @override
  final Iterable<Type> types = const [ForecastPeriod, _$ForecastPeriod];

  @override
  final String wireName = r'ForecastPeriod';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ForecastPeriod object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'end';
    yield serializers.serialize(
      object.end,
      specifiedType: const FullType(Date),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(ForecastPeriodKindEnum),
    );
    yield r'start';
    yield serializers.serialize(
      object.start,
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
    ForecastPeriod object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ForecastPeriodBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'end':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.end = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ForecastPeriodKindEnum),
          ) as ForecastPeriodKindEnum;
          result.kind = valueDes;
          break;
        case r'start':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.start = valueDes;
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
  ForecastPeriod deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ForecastPeriodBuilder();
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


class ForecastPeriodKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'BEFORE_SALARY')
  static const ForecastPeriodKindEnum BEFORE_SALARY = _$forecastPeriodKindEnum_BEFORE_SALARY;
  @BuiltValueEnumConst(wireName: r'SALARY_DAY')
  static const ForecastPeriodKindEnum SALARY_DAY = _$forecastPeriodKindEnum_SALARY_DAY;
  @BuiltValueEnumConst(wireName: r'AFTER_SALARY')
  static const ForecastPeriodKindEnum AFTER_SALARY = _$forecastPeriodKindEnum_AFTER_SALARY;
  @BuiltValueEnumConst(wireName: r'REST_OF_MONTH')
  static const ForecastPeriodKindEnum REST_OF_MONTH = _$forecastPeriodKindEnum_REST_OF_MONTH;

  static Serializer<ForecastPeriodKindEnum> get serializer => _$forecastPeriodKindEnumSerializer;

  const ForecastPeriodKindEnum._(String name): super(name);

  static BuiltSet<ForecastPeriodKindEnum> get values => _$forecastPeriodKindEnumValues;
  static ForecastPeriodKindEnum valueOf(String name) => _$forecastPeriodKindEnumValueOf(name);
}

