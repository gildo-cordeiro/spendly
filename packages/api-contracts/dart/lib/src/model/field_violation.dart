//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'field_violation.g.dart';

/// FieldViolation
///
/// Properties:
/// * [field] - Campo inválido; nulo para erro do objeto todo
/// * [message] 
@BuiltValue()
abstract class FieldViolation implements Built<FieldViolation, FieldViolationBuilder> {
  /// Campo inválido; nulo para erro do objeto todo
  @BuiltValueField(wireName: r'field')
  String? get field;

  @BuiltValueField(wireName: r'message')
  String get message;

  FieldViolation._();

  factory FieldViolation([void updates(FieldViolationBuilder b)]) = _$FieldViolation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FieldViolationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FieldViolation> get serializer => _$FieldViolationSerializer();
}

class _$FieldViolationSerializer implements PrimitiveSerializer<FieldViolation> {
  @override
  final Iterable<Type> types = const [FieldViolation, _$FieldViolation];

  @override
  final String wireName = r'FieldViolation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FieldViolation object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.field != null) {
      yield r'field';
      yield serializers.serialize(
        object.field,
        specifiedType: const FullType(String),
      );
    }
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    FieldViolation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FieldViolationBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'field':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.field = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.message = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FieldViolation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FieldViolationBuilder();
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


