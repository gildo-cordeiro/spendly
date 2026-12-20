//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'mood_criteria.g.dart';

/// Limites usados na avaliação, em pontos-base do que foi planejado
///
/// Properties:
/// * [goalToleranceBasisPoints] - Quanto uma meta pode ficar abaixo do ritmo esperado até o prazo antes de preocupar
/// * [healthyBasisPoints] - Até aqui, com tudo em dia, o humor é muito feliz
/// * [nearLimitBasisPoints] - A partir daqui o humor vira preocupado
@BuiltValue()
abstract class MoodCriteria implements Built<MoodCriteria, MoodCriteriaBuilder> {
  /// Quanto uma meta pode ficar abaixo do ritmo esperado até o prazo antes de preocupar
  @BuiltValueField(wireName: r'goalToleranceBasisPoints')
  int get goalToleranceBasisPoints;

  /// Até aqui, com tudo em dia, o humor é muito feliz
  @BuiltValueField(wireName: r'healthyBasisPoints')
  int get healthyBasisPoints;

  /// A partir daqui o humor vira preocupado
  @BuiltValueField(wireName: r'nearLimitBasisPoints')
  int get nearLimitBasisPoints;

  MoodCriteria._();

  factory MoodCriteria([void updates(MoodCriteriaBuilder b)]) = _$MoodCriteria;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MoodCriteriaBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MoodCriteria> get serializer => _$MoodCriteriaSerializer();
}

class _$MoodCriteriaSerializer implements PrimitiveSerializer<MoodCriteria> {
  @override
  final Iterable<Type> types = const [MoodCriteria, _$MoodCriteria];

  @override
  final String wireName = r'MoodCriteria';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MoodCriteria object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'goalToleranceBasisPoints';
    yield serializers.serialize(
      object.goalToleranceBasisPoints,
      specifiedType: const FullType(int),
    );
    yield r'healthyBasisPoints';
    yield serializers.serialize(
      object.healthyBasisPoints,
      specifiedType: const FullType(int),
    );
    yield r'nearLimitBasisPoints';
    yield serializers.serialize(
      object.nearLimitBasisPoints,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MoodCriteria object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MoodCriteriaBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'goalToleranceBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.goalToleranceBasisPoints = valueDes;
          break;
        case r'healthyBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.healthyBasisPoints = valueDes;
          break;
        case r'nearLimitBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.nearLimitBasisPoints = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MoodCriteria deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MoodCriteriaBuilder();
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


