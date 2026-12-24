//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'device_token_request.g.dart';

/// DeviceTokenRequest
///
/// Properties:
/// * [token] - Token de registro do aparelho no FCM
@BuiltValue()
abstract class DeviceTokenRequest implements Built<DeviceTokenRequest, DeviceTokenRequestBuilder> {
  /// Token de registro do aparelho no FCM
  @BuiltValueField(wireName: r'token')
  String get token;

  DeviceTokenRequest._();

  factory DeviceTokenRequest([void updates(DeviceTokenRequestBuilder b)]) = _$DeviceTokenRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DeviceTokenRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DeviceTokenRequest> get serializer => _$DeviceTokenRequestSerializer();
}

class _$DeviceTokenRequestSerializer implements PrimitiveSerializer<DeviceTokenRequest> {
  @override
  final Iterable<Type> types = const [DeviceTokenRequest, _$DeviceTokenRequest];

  @override
  final String wireName = r'DeviceTokenRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DeviceTokenRequest object, {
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
    DeviceTokenRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DeviceTokenRequestBuilder result,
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
  DeviceTokenRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DeviceTokenRequestBuilder();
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


