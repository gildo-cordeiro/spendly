//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mascot_preference_request.g.dart';

/// MascotPreferenceRequest
///
/// Properties:
/// * [character] 
/// * [color] - Uma das cores oficiais: #7058C8, #A99AE8, #5487CC, #70C6A5, #F4C56E ou #EF858C
@BuiltValue()
abstract class MascotPreferenceRequest implements Built<MascotPreferenceRequest, MascotPreferenceRequestBuilder> {
  @BuiltValueField(wireName: r'character')
  MascotPreferenceRequestCharacterEnum get character;
  // enum characterEnum {  PENNY,  MAX,  };

  /// Uma das cores oficiais: #7058C8, #A99AE8, #5487CC, #70C6A5, #F4C56E ou #EF858C
  @BuiltValueField(wireName: r'color')
  String get color;

  MascotPreferenceRequest._();

  factory MascotPreferenceRequest([void updates(MascotPreferenceRequestBuilder b)]) = _$MascotPreferenceRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MascotPreferenceRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MascotPreferenceRequest> get serializer => _$MascotPreferenceRequestSerializer();
}

class _$MascotPreferenceRequestSerializer implements PrimitiveSerializer<MascotPreferenceRequest> {
  @override
  final Iterable<Type> types = const [MascotPreferenceRequest, _$MascotPreferenceRequest];

  @override
  final String wireName = r'MascotPreferenceRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MascotPreferenceRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'character';
    yield serializers.serialize(
      object.character,
      specifiedType: const FullType(MascotPreferenceRequestCharacterEnum),
    );
    yield r'color';
    yield serializers.serialize(
      object.color,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MascotPreferenceRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MascotPreferenceRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'character':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MascotPreferenceRequestCharacterEnum),
          ) as MascotPreferenceRequestCharacterEnum;
          result.character = valueDes;
          break;
        case r'color':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.color = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MascotPreferenceRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MascotPreferenceRequestBuilder();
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


class MascotPreferenceRequestCharacterEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PENNY')
  static const MascotPreferenceRequestCharacterEnum PENNY = _$mascotPreferenceRequestCharacterEnum_PENNY;
  @BuiltValueEnumConst(wireName: r'MAX')
  static const MascotPreferenceRequestCharacterEnum MAX = _$mascotPreferenceRequestCharacterEnum_MAX;

  static Serializer<MascotPreferenceRequestCharacterEnum> get serializer => _$mascotPreferenceRequestCharacterEnumSerializer;

  const MascotPreferenceRequestCharacterEnum._(String name): super(name);

  static BuiltSet<MascotPreferenceRequestCharacterEnum> get values => _$mascotPreferenceRequestCharacterEnumValues;
  static MascotPreferenceRequestCharacterEnum valueOf(String name) => _$mascotPreferenceRequestCharacterEnumValueOf(name);
}

