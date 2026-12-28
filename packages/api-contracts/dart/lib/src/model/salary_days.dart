//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/salary_suggestion.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'salary_days.g.dart';

/// SalaryDays
///
/// Properties:
/// * [days] 
/// * [suggestions] 
@BuiltValue()
abstract class SalaryDays implements Built<SalaryDays, SalaryDaysBuilder> {
  @BuiltValueField(wireName: r'days')
  BuiltList<int> get days;

  @BuiltValueField(wireName: r'suggestions')
  BuiltList<SalarySuggestion> get suggestions;

  SalaryDays._();

  factory SalaryDays([void updates(SalaryDaysBuilder b)]) = _$SalaryDays;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SalaryDaysBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SalaryDays> get serializer => _$SalaryDaysSerializer();
}

class _$SalaryDaysSerializer implements PrimitiveSerializer<SalaryDays> {
  @override
  final Iterable<Type> types = const [SalaryDays, _$SalaryDays];

  @override
  final String wireName = r'SalaryDays';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SalaryDays object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'days';
    yield serializers.serialize(
      object.days,
      specifiedType: const FullType(BuiltList, [FullType(int)]),
    );
    yield r'suggestions';
    yield serializers.serialize(
      object.suggestions,
      specifiedType: const FullType(BuiltList, [FullType(SalarySuggestion)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SalaryDays object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SalaryDaysBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'days':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(int)]),
          ) as BuiltList<int>;
          result.days.replace(valueDes);
          break;
        case r'suggestions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(SalarySuggestion)]),
          ) as BuiltList<SalarySuggestion>;
          result.suggestions.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SalaryDays deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SalaryDaysBuilder();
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


