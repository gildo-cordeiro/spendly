//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'confirm_email_request.g.dart';

/// ConfirmEmailRequest
///
/// Properties:
/// * [token] 
@BuiltValue()
abstract class ConfirmEmailRequest implements Built<ConfirmEmailRequest, ConfirmEmailRequestBuilder> {
  @BuiltValueField(wireName: r'token')
  String get token;

  ConfirmEmailRequest._();

  factory ConfirmEmailRequest([void updates(ConfirmEmailRequestBuilder b)]) = _$ConfirmEmailRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ConfirmEmailRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ConfirmEmailRequest> get serializer => _$ConfirmEmailRequestSerializer();
}

class _$ConfirmEmailRequestSerializer implements PrimitiveSerializer<ConfirmEmailRequest> {
  @override
  final Iterable<Type> types = const [ConfirmEmailRequest, _$ConfirmEmailRequest];

  @override
  final String wireName = r'ConfirmEmailRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ConfirmEmailRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'token';
    yield serializers.serialize(
      object.token,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ConfirmEmailRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ConfirmEmailRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.token = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ConfirmEmailRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ConfirmEmailRequestBuilder();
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


