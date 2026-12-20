//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'shared_account_member.g.dart';

/// SharedAccountMember
///
/// Properties:
/// * [joinedAt] 
/// * [name] 
/// * [userId] 
@BuiltValue()
abstract class SharedAccountMember implements Built<SharedAccountMember, SharedAccountMemberBuilder> {
  @BuiltValueField(wireName: r'joinedAt')
  DateTime get joinedAt;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'userId')
  String get userId;

  SharedAccountMember._();

  factory SharedAccountMember([void updates(SharedAccountMemberBuilder b)]) = _$SharedAccountMember;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SharedAccountMemberBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SharedAccountMember> get serializer => _$SharedAccountMemberSerializer();
}

class _$SharedAccountMemberSerializer implements PrimitiveSerializer<SharedAccountMember> {
  @override
  final Iterable<Type> types = const [SharedAccountMember, _$SharedAccountMember];

  @override
  final String wireName = r'SharedAccountMember';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SharedAccountMember object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'joinedAt';
    yield serializers.serialize(
      object.joinedAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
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
    SharedAccountMember object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SharedAccountMemberBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'joinedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.joinedAt = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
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
  SharedAccountMember deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SharedAccountMemberBuilder();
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


