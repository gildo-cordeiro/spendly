//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'goal_request.g.dart';

/// GoalRequest
///
/// Properties:
/// * [deadline] - Prazo opcional
/// * [name] 
/// * [targetCents] - Valor da meta em centavos
@BuiltValue()
abstract class GoalRequest implements Built<GoalRequest, GoalRequestBuilder> {
  /// Prazo opcional
  @BuiltValueField(wireName: r'deadline')
  Date? get deadline;

  @BuiltValueField(wireName: r'name')
  String get name;

  /// Valor da meta em centavos
  @BuiltValueField(wireName: r'targetCents')
  int get targetCents;

  GoalRequest._();

  factory GoalRequest([void updates(GoalRequestBuilder b)]) = _$GoalRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GoalRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GoalRequest> get serializer => _$GoalRequestSerializer();
}

class _$GoalRequestSerializer implements PrimitiveSerializer<GoalRequest> {
  @override
  final Iterable<Type> types = const [GoalRequest, _$GoalRequest];

  @override
  final String wireName = r'GoalRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GoalRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.deadline != null) {
      yield r'deadline';
      yield serializers.serialize(
        object.deadline,
        specifiedType: const FullType.nullable(Date),
      );
    }
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'targetCents';
    yield serializers.serialize(
      object.targetCents,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    GoalRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GoalRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'deadline':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.deadline = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'targetCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.targetCents = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  GoalRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GoalRequestBuilder();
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


