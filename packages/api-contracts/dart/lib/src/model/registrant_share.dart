//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'registrant_share.g.dart';

/// RegistrantShare
///
/// Properties:
/// * [name] 
/// * [shareBasisPoints] - Participação no total do mês em pontos-base (10000 = 100%); as participações da lista somam 10000
/// * [totalCents] 
/// * [userId] 
@BuiltValue()
abstract class RegistrantShare implements Built<RegistrantShare, RegistrantShareBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  /// Participação no total do mês em pontos-base (10000 = 100%); as participações da lista somam 10000
  @BuiltValueField(wireName: r'shareBasisPoints')
  int get shareBasisPoints;

  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  @BuiltValueField(wireName: r'userId')
  String get userId;

  RegistrantShare._();

  factory RegistrantShare([void updates(RegistrantShareBuilder b)]) = _$RegistrantShare;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RegistrantShareBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RegistrantShare> get serializer => _$RegistrantShareSerializer();
}

class _$RegistrantShareSerializer implements PrimitiveSerializer<RegistrantShare> {
  @override
  final Iterable<Type> types = const [RegistrantShare, _$RegistrantShare];

  @override
  final String wireName = r'RegistrantShare';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RegistrantShare object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'shareBasisPoints';
    yield serializers.serialize(
      object.shareBasisPoints,
      specifiedType: const FullType(int),
    );
    yield r'totalCents';
    yield serializers.serialize(
      object.totalCents,
      specifiedType: const FullType(int),
    );
    yield r'userId';
    yield serializers.serialize(
      object.userId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RegistrantShare object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RegistrantShareBuilder result,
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
        case r'shareBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.shareBasisPoints = valueDes;
          break;
        case r'totalCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.totalCents = valueDes;
          break;
        case r'userId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.userId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RegistrantShare deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RegistrantShareBuilder();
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


