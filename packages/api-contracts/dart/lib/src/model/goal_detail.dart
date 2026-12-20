//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/goal.dart';
import 'package:spendly_api/src/model/goal_contribution.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'goal_detail.g.dart';

/// GoalDetail
///
/// Properties:
/// * [contributions] - Aportes, do mais recente para o mais antigo
/// * [goal] 
@BuiltValue()
abstract class GoalDetail implements Built<GoalDetail, GoalDetailBuilder> {
  /// Aportes, do mais recente para o mais antigo
  @BuiltValueField(wireName: r'contributions')
  BuiltList<GoalContribution> get contributions;

  @BuiltValueField(wireName: r'goal')
  Goal get goal;

  GoalDetail._();

  factory GoalDetail([void updates(GoalDetailBuilder b)]) = _$GoalDetail;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GoalDetailBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GoalDetail> get serializer => _$GoalDetailSerializer();
}

class _$GoalDetailSerializer implements PrimitiveSerializer<GoalDetail> {
  @override
  final Iterable<Type> types = const [GoalDetail, _$GoalDetail];

  @override
  final String wireName = r'GoalDetail';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GoalDetail object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'contributions';
    yield serializers.serialize(
      object.contributions,
      specifiedType: const FullType(BuiltList, [FullType(GoalContribution)]),
    );
    yield r'goal';
    yield serializers.serialize(
      object.goal,
      specifiedType: const FullType(Goal),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    GoalDetail object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GoalDetailBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'contributions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(GoalContribution)]),
          ) as BuiltList<GoalContribution>;
          result.contributions.replace(valueDes);
          break;
        case r'goal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Goal),
          ) as Goal;
          result.goal.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  GoalDetail deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GoalDetailBuilder();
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


