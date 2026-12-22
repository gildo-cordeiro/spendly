//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'connector_authorization_preview.g.dart';

/// ConnectorAuthorizationPreview
///
/// Properties:
/// * [clientName] - Nome que o aplicativo deu ao se registrar; não é verificado
/// * [permissions] - O que a conexão libera
/// * [redirectHost] 
/// * [redirectUri] - Endereço para onde o navegador volta depois da resposta
@BuiltValue()
abstract class ConnectorAuthorizationPreview implements Built<ConnectorAuthorizationPreview, ConnectorAuthorizationPreviewBuilder> {
  /// Nome que o aplicativo deu ao se registrar; não é verificado
  @BuiltValueField(wireName: r'clientName')
  String get clientName;

  /// O que a conexão libera
  @BuiltValueField(wireName: r'permissions')
  BuiltList<String> get permissions;

  @BuiltValueField(wireName: r'redirectHost')
  String get redirectHost;

  /// Endereço para onde o navegador volta depois da resposta
  @BuiltValueField(wireName: r'redirectUri')
  String get redirectUri;

  ConnectorAuthorizationPreview._();

  factory ConnectorAuthorizationPreview([void updates(ConnectorAuthorizationPreviewBuilder b)]) = _$ConnectorAuthorizationPreview;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ConnectorAuthorizationPreviewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ConnectorAuthorizationPreview> get serializer => _$ConnectorAuthorizationPreviewSerializer();
}

class _$ConnectorAuthorizationPreviewSerializer implements PrimitiveSerializer<ConnectorAuthorizationPreview> {
  @override
  final Iterable<Type> types = const [ConnectorAuthorizationPreview, _$ConnectorAuthorizationPreview];

  @override
  final String wireName = r'ConnectorAuthorizationPreview';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ConnectorAuthorizationPreview object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'clientName';
    yield serializers.serialize(
      object.clientName,
      specifiedType: const FullType(String),
    );
    yield r'permissions';
    yield serializers.serialize(
      object.permissions,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'redirectHost';
    yield serializers.serialize(
      object.redirectHost,
      specifiedType: const FullType(String),
    );
    yield r'redirectUri';
    yield serializers.serialize(
      object.redirectUri,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ConnectorAuthorizationPreview object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ConnectorAuthorizationPreviewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'clientName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.clientName = valueDes;
          break;
        case r'permissions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.permissions.replace(valueDes);
          break;
        case r'redirectHost':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.redirectHost = valueDes;
          break;
        case r'redirectUri':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.redirectUri = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ConnectorAuthorizationPreview deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ConnectorAuthorizationPreviewBuilder();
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


