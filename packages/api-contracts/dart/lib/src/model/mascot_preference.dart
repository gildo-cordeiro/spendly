//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mascot_preference.g.dart';

/// MascotPreference
///
/// Properties:
/// * [character] - Personagem escolhido
/// * [color] - Cor da pelagem, em HEX
@BuiltValue()
abstract class MascotPreference implements Built<MascotPreference, MascotPreferenceBuilder> {
  /// Personagem escolhido
  @BuiltValueField(wireName: r'character')
  MascotPreferenceCharacterEnum get character;
  // enum characterEnum {  PENNY,  MAX,  };

  /// Cor da pelagem, em HEX
  @BuiltValueField(wireName: r'color')
  String get color;

  MascotPreference._();

  factory MascotPreference([void updates(MascotPreferenceBuilder b)]) = _$MascotPreference;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MascotPreferenceBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MascotPreference> get serializer => _$MascotPreferenceSerializer();
}

class _$MascotPreferenceSerializer implements PrimitiveSerializer<MascotPreference> {
  @override
  final Iterable<Type> types = const [MascotPreference, _$MascotPreference];

  @override
  final String wireName = r'MascotPreference';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MascotPreference object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'character';
    yield serializers.serialize(
      object.character,
      specifiedType: const FullType(MascotPreferenceCharacterEnum),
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
    MascotPreference object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MascotPreferenceBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'character':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MascotPreferenceCharacterEnum),
          ) as MascotPreferenceCharacterEnum;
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
  MascotPreference deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MascotPreferenceBuilder();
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


/// Personagem escolhido
class MascotPreferenceCharacterEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PENNY')
  static const MascotPreferenceCharacterEnum PENNY = _$mascotPreferenceCharacterEnum_PENNY;
  @BuiltValueEnumConst(wireName: r'MAX')
  static const MascotPreferenceCharacterEnum MAX = _$mascotPreferenceCharacterEnum_MAX;

  static Serializer<MascotPreferenceCharacterEnum> get serializer => _$mascotPreferenceCharacterEnumSerializer;

  const MascotPreferenceCharacterEnum._(String name): super(name);

  static BuiltSet<MascotPreferenceCharacterEnum> get values => _$mascotPreferenceCharacterEnumValues;
  static MascotPreferenceCharacterEnum valueOf(String name) => _$mascotPreferenceCharacterEnumValueOf(name);
}

