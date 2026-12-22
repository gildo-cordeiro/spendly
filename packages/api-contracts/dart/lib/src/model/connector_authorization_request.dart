//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'connector_authorization_request.g.dart';

/// ConnectorAuthorizationRequest
///
/// Properties:
/// * [clientId] 
/// * [codeChallenge] 
/// * [codeChallengeMethod] 
/// * [redirectUri] 
/// * [responseType] 
/// * [state] 
@BuiltValue()
abstract class ConnectorAuthorizationRequest implements Built<ConnectorAuthorizationRequest, ConnectorAuthorizationRequestBuilder> {
  @BuiltValueField(wireName: r'clientId')
  String get clientId;

  @BuiltValueField(wireName: r'codeChallenge')
  String get codeChallenge;

  @BuiltValueField(wireName: r'codeChallengeMethod')
  String get codeChallengeMethod;

  @BuiltValueField(wireName: r'redirectUri')
  String get redirectUri;

  @BuiltValueField(wireName: r'responseType')
  String get responseType;

  @BuiltValueField(wireName: r'state')
  String? get state;

  ConnectorAuthorizationRequest._();

  factory ConnectorAuthorizationRequest([void updates(ConnectorAuthorizationRequestBuilder b)]) = _$ConnectorAuthorizationRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ConnectorAuthorizationRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ConnectorAuthorizationRequest> get serializer => _$ConnectorAuthorizationRequestSerializer();
}

class _$ConnectorAuthorizationRequestSerializer implements PrimitiveSerializer<ConnectorAuthorizationRequest> {
  @override
  final Iterable<Type> types = const [ConnectorAuthorizationRequest, _$ConnectorAuthorizationRequest];

  @override
  final String wireName = r'ConnectorAuthorizationRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ConnectorAuthorizationRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'clientId';
    yield serializers.serialize(
      object.clientId,
      specifiedType: const FullType(String),
    );
    yield r'codeChallenge';
    yield serializers.serialize(
      object.codeChallenge,
      specifiedType: const FullType(String),
    );
    yield r'codeChallengeMethod';
    yield serializers.serialize(
      object.codeChallengeMethod,
      specifiedType: const FullType(String),
    );
    yield r'redirectUri';
    yield serializers.serialize(
      object.redirectUri,
      specifiedType: const FullType(String),
    );
    yield r'responseType';
    yield serializers.serialize(
      object.responseType,
      specifiedType: const FullType(String),
    );
    if (object.state != null) {
      yield r'state';
      yield serializers.serialize(
        object.state,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ConnectorAuthorizationRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ConnectorAuthorizationRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'clientId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.clientId = valueDes;
          break;
        case r'codeChallenge':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.codeChallenge = valueDes;
          break;
        case r'codeChallengeMethod':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.codeChallengeMethod = valueDes;
          break;
        case r'redirectUri':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.redirectUri = valueDes;
          break;
        case r'responseType':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.responseType = valueDes;
          break;
        case r'state':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.state = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ConnectorAuthorizationRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ConnectorAuthorizationRequestBuilder();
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


