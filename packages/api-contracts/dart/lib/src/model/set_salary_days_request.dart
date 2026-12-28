//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'set_salary_days_request.g.dart';

/// SetSalaryDaysRequest
///
/// Properties:
/// * [days] - Dias do mês (1 a 31), de 1 a 4; dia maior que o mês vale o último dia
@BuiltValue()
abstract class SetSalaryDaysRequest implements Built<SetSalaryDaysRequest, SetSalaryDaysRequestBuilder> {
  /// Dias do mês (1 a 31), de 1 a 4; dia maior que o mês vale o último dia
  @BuiltValueField(wireName: r'days')
  BuiltList<int> get days;

  SetSalaryDaysRequest._();

  factory SetSalaryDaysRequest([void updates(SetSalaryDaysRequestBuilder b)]) = _$SetSalaryDaysRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SetSalaryDaysRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SetSalaryDaysRequest> get serializer => _$SetSalaryDaysRequestSerializer();
}

class _$SetSalaryDaysRequestSerializer implements PrimitiveSerializer<SetSalaryDaysRequest> {
  @override
  final Iterable<Type> types = const [SetSalaryDaysRequest, _$SetSalaryDaysRequest];

  @override
  final String wireName = r'SetSalaryDaysRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SetSalaryDaysRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'days';
    yield serializers.serialize(
      object.days,
      specifiedType: const FullType(BuiltList, [FullType(int)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SetSalaryDaysRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SetSalaryDaysRequestBuilder result,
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SetSalaryDaysRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SetSalaryDaysRequestBuilder();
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


