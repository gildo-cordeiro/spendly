//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'shared_account_invitation.g.dart';

/// SharedAccountInvitation
///
/// Properties:
/// * [createdAt] 
/// * [email] 
/// * [expiresAt] 
/// * [id] 
/// * [status] 
@BuiltValue()
abstract class SharedAccountInvitation implements Built<SharedAccountInvitation, SharedAccountInvitationBuilder> {
  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'email')
  String get email;

  @BuiltValueField(wireName: r'expiresAt')
  DateTime get expiresAt;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'status')
  SharedAccountInvitationStatusEnum get status;
  // enum statusEnum {  PENDING,  ACCEPTED,  DECLINED,  CANCELED,  };

  SharedAccountInvitation._();

  factory SharedAccountInvitation([void updates(SharedAccountInvitationBuilder b)]) = _$SharedAccountInvitation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SharedAccountInvitationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SharedAccountInvitation> get serializer => _$SharedAccountInvitationSerializer();
}

class _$SharedAccountInvitationSerializer implements PrimitiveSerializer<SharedAccountInvitation> {
  @override
  final Iterable<Type> types = const [SharedAccountInvitation, _$SharedAccountInvitation];

  @override
  final String wireName = r'SharedAccountInvitation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SharedAccountInvitation object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'email';
    yield serializers.serialize(
      object.email,
      specifiedType: const FullType(String),
    );
    yield r'expiresAt';
    yield serializers.serialize(
      object.expiresAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(SharedAccountInvitationStatusEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SharedAccountInvitation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SharedAccountInvitationBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.email = valueDes;
          break;
        case r'expiresAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.expiresAt = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SharedAccountInvitationStatusEnum),
          ) as SharedAccountInvitationStatusEnum;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SharedAccountInvitation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SharedAccountInvitationBuilder();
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


class SharedAccountInvitationStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PENDING')
  static const SharedAccountInvitationStatusEnum PENDING = _$sharedAccountInvitationStatusEnum_PENDING;
  @BuiltValueEnumConst(wireName: r'ACCEPTED')
  static const SharedAccountInvitationStatusEnum ACCEPTED = _$sharedAccountInvitationStatusEnum_ACCEPTED;
  @BuiltValueEnumConst(wireName: r'DECLINED')
  static const SharedAccountInvitationStatusEnum DECLINED = _$sharedAccountInvitationStatusEnum_DECLINED;
  @BuiltValueEnumConst(wireName: r'CANCELED')
  static const SharedAccountInvitationStatusEnum CANCELED = _$sharedAccountInvitationStatusEnum_CANCELED;

  static Serializer<SharedAccountInvitationStatusEnum> get serializer => _$sharedAccountInvitationStatusEnumSerializer;

  const SharedAccountInvitationStatusEnum._(String name): super(name);

  static BuiltSet<SharedAccountInvitationStatusEnum> get values => _$sharedAccountInvitationStatusEnumValues;
  static SharedAccountInvitationStatusEnum valueOf(String name) => _$sharedAccountInvitationStatusEnumValueOf(name);
}

