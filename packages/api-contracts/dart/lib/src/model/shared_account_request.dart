//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'shared_account_request.g.dart';

/// SharedAccountRequest
///
/// Properties:
/// * [name] - Nome da conta compartilhada
@BuiltValue()
abstract class SharedAccountRequest implements Built<SharedAccountRequest, SharedAccountRequestBuilder> {
  /// Nome da conta compartilhada
  @BuiltValueField(wireName: r'name')
  String get name;

  SharedAccountRequest._();

  factory SharedAccountRequest([void updates(SharedAccountRequestBuilder b)]) = _$SharedAccountRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SharedAccountRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SharedAccountRequest> get serializer => _$SharedAccountRequestSerializer();
}

class _$SharedAccountRequestSerializer implements PrimitiveSerializer<SharedAccountRequest> {
  @override
  final Iterable<Type> types = const [SharedAccountRequest, _$SharedAccountRequest];

  @override
  final String wireName = r'SharedAccountRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SharedAccountRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SharedAccountRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SharedAccountRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SharedAccountRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SharedAccountRequestBuilder();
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


