//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mood_reason.g.dart';

/// MoodReason
///
/// Properties:
/// * [code] 
/// * [message] - Explicação curta, pronta para exibir
/// * [usedBasisPoints] - Percentual usado em pontos-base (10000 = 100%), quando se aplica; nos motivos de meta é o menor progresso das metas afetadas
@BuiltValue()
abstract class MoodReason implements Built<MoodReason, MoodReasonBuilder> {
  @BuiltValueField(wireName: r'code')
  MoodReasonCodeEnum get code;
  // enum codeEnum {  NO_DATA,  ON_TRACK,  BUDGET_NEAR_LIMIT,  BUDGET_EXCEEDED,  PLAN_GROUP_NEAR_LIMIT,  PLAN_GROUP_EXCEEDED,  INCOME_NEAR_LIMIT,  INCOME_EXCEEDED,  GOAL_BEHIND_SCHEDULE,  GOAL_OVERDUE,  };

  /// Explicação curta, pronta para exibir
  @BuiltValueField(wireName: r'message')
  String get message;

  /// Percentual usado em pontos-base (10000 = 100%), quando se aplica; nos motivos de meta é o menor progresso das metas afetadas
  @BuiltValueField(wireName: r'usedBasisPoints')
  int? get usedBasisPoints;

  MoodReason._();

  factory MoodReason([void updates(MoodReasonBuilder b)]) = _$MoodReason;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MoodReasonBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MoodReason> get serializer => _$MoodReasonSerializer();
}

class _$MoodReasonSerializer implements PrimitiveSerializer<MoodReason> {
  @override
  final Iterable<Type> types = const [MoodReason, _$MoodReason];

  @override
  final String wireName = r'MoodReason';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MoodReason object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(MoodReasonCodeEnum),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(String),
    );
    if (object.usedBasisPoints != null) {
      yield r'usedBasisPoints';
      yield serializers.serialize(
        object.usedBasisPoints,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MoodReason object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MoodReasonBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MoodReasonCodeEnum),
          ) as MoodReasonCodeEnum;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.message = valueDes;
          break;
        case r'usedBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.usedBasisPoints = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MoodReason deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MoodReasonBuilder();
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


class MoodReasonCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NO_DATA')
  static const MoodReasonCodeEnum NO_DATA = _$moodReasonCodeEnum_NO_DATA;
  @BuiltValueEnumConst(wireName: r'ON_TRACK')
  static const MoodReasonCodeEnum ON_TRACK = _$moodReasonCodeEnum_ON_TRACK;
  @BuiltValueEnumConst(wireName: r'BUDGET_NEAR_LIMIT')
  static const MoodReasonCodeEnum BUDGET_NEAR_LIMIT = _$moodReasonCodeEnum_BUDGET_NEAR_LIMIT;
  @BuiltValueEnumConst(wireName: r'BUDGET_EXCEEDED')
  static const MoodReasonCodeEnum BUDGET_EXCEEDED = _$moodReasonCodeEnum_BUDGET_EXCEEDED;
  @BuiltValueEnumConst(wireName: r'PLAN_GROUP_NEAR_LIMIT')
  static const MoodReasonCodeEnum PLAN_GROUP_NEAR_LIMIT = _$moodReasonCodeEnum_PLAN_GROUP_NEAR_LIMIT;
  @BuiltValueEnumConst(wireName: r'PLAN_GROUP_EXCEEDED')
  static const MoodReasonCodeEnum PLAN_GROUP_EXCEEDED = _$moodReasonCodeEnum_PLAN_GROUP_EXCEEDED;
  @BuiltValueEnumConst(wireName: r'INCOME_NEAR_LIMIT')
  static const MoodReasonCodeEnum INCOME_NEAR_LIMIT = _$moodReasonCodeEnum_INCOME_NEAR_LIMIT;
  @BuiltValueEnumConst(wireName: r'INCOME_EXCEEDED')
  static const MoodReasonCodeEnum INCOME_EXCEEDED = _$moodReasonCodeEnum_INCOME_EXCEEDED;
  @BuiltValueEnumConst(wireName: r'GOAL_BEHIND_SCHEDULE')
  static const MoodReasonCodeEnum GOAL_BEHIND_SCHEDULE = _$moodReasonCodeEnum_GOAL_BEHIND_SCHEDULE;
  @BuiltValueEnumConst(wireName: r'GOAL_OVERDUE')
  static const MoodReasonCodeEnum GOAL_OVERDUE = _$moodReasonCodeEnum_GOAL_OVERDUE;

  static Serializer<MoodReasonCodeEnum> get serializer => _$moodReasonCodeEnumSerializer;

  const MoodReasonCodeEnum._(String name): super(name);

  static BuiltSet<MoodReasonCodeEnum> get values => _$moodReasonCodeEnumValues;
  static MoodReasonCodeEnum valueOf(String name) => _$moodReasonCodeEnumValueOf(name);
}

