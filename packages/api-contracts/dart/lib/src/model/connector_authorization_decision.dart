//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/connector_authorization_request.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'connector_authorization_decision.g.dart';

/// ConnectorAuthorizationDecision
///
/// Properties:
/// * [approve] - true autoriza; false recusa e devolve access_denied ao aplicativo
/// * [request] 
@BuiltValue()
abstract class ConnectorAuthorizationDecision implements Built<ConnectorAuthorizationDecision, ConnectorAuthorizationDecisionBuilder> {
  /// true autoriza; false recusa e devolve access_denied ao aplicativo
  @BuiltValueField(wireName: r'approve')
  bool get approve;

  @BuiltValueField(wireName: r'request')
  ConnectorAuthorizationRequest get request;

  ConnectorAuthorizationDecision._();

  factory ConnectorAuthorizationDecision([void updates(ConnectorAuthorizationDecisionBuilder b)]) = _$ConnectorAuthorizationDecision;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ConnectorAuthorizationDecisionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ConnectorAuthorizationDecision> get serializer => _$ConnectorAuthorizationDecisionSerializer();
}

class _$ConnectorAuthorizationDecisionSerializer implements PrimitiveSerializer<ConnectorAuthorizationDecision> {
  @override
  final Iterable<Type> types = const [ConnectorAuthorizationDecision, _$ConnectorAuthorizationDecision];

  @override
  final String wireName = r'ConnectorAuthorizationDecision';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ConnectorAuthorizationDecision object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'approve';
    yield serializers.serialize(
      object.approve,
      specifiedType: const FullType(bool),
    );
    yield r'request';
    yield serializers.serialize(
      object.request,
      specifiedType: const FullType(ConnectorAuthorizationRequest),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ConnectorAuthorizationDecision object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ConnectorAuthorizationDecisionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'approve':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.approve = valueDes;
          break;
        case r'request':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ConnectorAuthorizationRequest),
          ) as ConnectorAuthorizationRequest;
          result.request.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ConnectorAuthorizationDecision deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ConnectorAuthorizationDecisionBuilder();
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


