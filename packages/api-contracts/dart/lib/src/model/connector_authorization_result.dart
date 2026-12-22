//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'connector_authorization_result.g.dart';

/// ConnectorAuthorizationResult
///
/// Properties:
/// * [redirectUrl] - Endereço para onde enviar o navegador, com o código ou o erro
@BuiltValue()
abstract class ConnectorAuthorizationResult implements Built<ConnectorAuthorizationResult, ConnectorAuthorizationResultBuilder> {
  /// Endereço para onde enviar o navegador, com o código ou o erro
  @BuiltValueField(wireName: r'redirectUrl')
  String get redirectUrl;

  ConnectorAuthorizationResult._();

  factory ConnectorAuthorizationResult([void updates(ConnectorAuthorizationResultBuilder b)]) = _$ConnectorAuthorizationResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ConnectorAuthorizationResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ConnectorAuthorizationResult> get serializer => _$ConnectorAuthorizationResultSerializer();
}

class _$ConnectorAuthorizationResultSerializer implements PrimitiveSerializer<ConnectorAuthorizationResult> {
  @override
  final Iterable<Type> types = const [ConnectorAuthorizationResult, _$ConnectorAuthorizationResult];

  @override
  final String wireName = r'ConnectorAuthorizationResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ConnectorAuthorizationResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'redirectUrl';
    yield serializers.serialize(
      object.redirectUrl,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ConnectorAuthorizationResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ConnectorAuthorizationResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'redirectUrl':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.redirectUrl = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ConnectorAuthorizationResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ConnectorAuthorizationResultBuilder();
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


