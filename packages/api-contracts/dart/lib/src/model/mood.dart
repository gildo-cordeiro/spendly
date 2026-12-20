//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/mood_reason.dart';
import 'package:spendly_api/src/model/mood_criteria.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mood.g.dart';

/// Mood
///
/// Properties:
/// * [criteria] 
/// * [message] - Mensagem acolhedora do mascote, no tom do perfil (pessoal ou do casal)
/// * [month] 
/// * [mood] 
/// * [reasons] - Por que o humor é este; sempre ao menos um item
@BuiltValue()
abstract class Mood implements Built<Mood, MoodBuilder> {
  @BuiltValueField(wireName: r'criteria')
  MoodCriteria get criteria;

  /// Mensagem acolhedora do mascote, no tom do perfil (pessoal ou do casal)
  @BuiltValueField(wireName: r'message')
  String get message;

  @BuiltValueField(wireName: r'month')
  String get month;

  @BuiltValueField(wireName: r'mood')
  MoodMoodEnum get mood;
  // enum moodEnum {  VERY_HAPPY,  CALM,  WORRIED,  SAD,  };

  /// Por que o humor é este; sempre ao menos um item
  @BuiltValueField(wireName: r'reasons')
  BuiltList<MoodReason> get reasons;

  Mood._();

  factory Mood([void updates(MoodBuilder b)]) = _$Mood;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MoodBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Mood> get serializer => _$MoodSerializer();
}

class _$MoodSerializer implements PrimitiveSerializer<Mood> {
  @override
  final Iterable<Type> types = const [Mood, _$Mood];

  @override
  final String wireName = r'Mood';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Mood object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'criteria';
    yield serializers.serialize(
      object.criteria,
      specifiedType: const FullType(MoodCriteria),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(String),
    );
    yield r'month';
    yield serializers.serialize(
      object.month,
      specifiedType: const FullType(String),
    );
    yield r'mood';
    yield serializers.serialize(
      object.mood,
      specifiedType: const FullType(MoodMoodEnum),
    );
    yield r'reasons';
    yield serializers.serialize(
      object.reasons,
      specifiedType: const FullType(BuiltList, [FullType(MoodReason)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Mood object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MoodBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'criteria':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MoodCriteria),
          ) as MoodCriteria;
          result.criteria.replace(valueDes);
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.message = valueDes;
          break;
        case r'month':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.month = valueDes;
          break;
        case r'mood':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MoodMoodEnum),
          ) as MoodMoodEnum;
          result.mood = valueDes;
          break;
        case r'reasons':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(MoodReason)]),
          ) as BuiltList<MoodReason>;
          result.reasons.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Mood deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MoodBuilder();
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


class MoodMoodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'VERY_HAPPY')
  static const MoodMoodEnum VERY_HAPPY = _$moodMoodEnum_VERY_HAPPY;
  @BuiltValueEnumConst(wireName: r'CALM')
  static const MoodMoodEnum CALM = _$moodMoodEnum_CALM;
  @BuiltValueEnumConst(wireName: r'WORRIED')
  static const MoodMoodEnum WORRIED = _$moodMoodEnum_WORRIED;
  @BuiltValueEnumConst(wireName: r'SAD')
  static const MoodMoodEnum SAD = _$moodMoodEnum_SAD;

  static Serializer<MoodMoodEnum> get serializer => _$moodMoodEnumSerializer;

  const MoodMoodEnum._(String name): super(name);

  static BuiltSet<MoodMoodEnum> get values => _$moodMoodEnumValues;
  static MoodMoodEnum valueOf(String name) => _$moodMoodEnumValueOf(name);
}

