//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'invitation_preview.g.dart';

/// InvitationPreview
///
/// Properties:
/// * [accountName] 
/// * [expiresAt] 
/// * [invitedByName] 
@BuiltValue()
abstract class InvitationPreview implements Built<InvitationPreview, InvitationPreviewBuilder> {
  @BuiltValueField(wireName: r'accountName')
  String get accountName;

  @BuiltValueField(wireName: r'expiresAt')
  DateTime get expiresAt;

  @BuiltValueField(wireName: r'invitedByName')
  String get invitedByName;

  InvitationPreview._();

  factory InvitationPreview([void updates(InvitationPreviewBuilder b)]) = _$InvitationPreview;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InvitationPreviewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<InvitationPreview> get serializer => _$InvitationPreviewSerializer();
}

class _$InvitationPreviewSerializer implements PrimitiveSerializer<InvitationPreview> {
  @override
  final Iterable<Type> types = const [InvitationPreview, _$InvitationPreview];

  @override
  final String wireName = r'InvitationPreview';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InvitationPreview object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'accountName';
    yield serializers.serialize(
      object.accountName,
      specifiedType: const FullType(String),
    );
    yield r'expiresAt';
    yield serializers.serialize(
      object.expiresAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'invitedByName';
    yield serializers.serialize(
      object.invitedByName,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    InvitationPreview object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required InvitationPreviewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'accountName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.accountName = valueDes;
          break;
        case r'expiresAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.expiresAt = valueDes;
          break;
        case r'invitedByName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.invitedByName = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  InvitationPreview deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InvitationPreviewBuilder();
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


