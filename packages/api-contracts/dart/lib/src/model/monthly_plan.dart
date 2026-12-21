//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/group_indicator.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'monthly_plan.g.dart';

/// MonthlyPlan
///
/// Properties:
/// * [groups] - Necessidades, desejos e poupança, nesta ordem
/// * [incomeCents] - Soma das receitas do mês em centavos; base dos valores planejados
/// * [month] 
/// * [spendingCeilingCents] - Teto de gastos do mês em centavos: necessidades mais desejos planejados
/// * [unclassifiedCents] - Gasto em categorias sem classificação, fora dos três grupos, em centavos
@BuiltValue()
abstract class MonthlyPlan implements Built<MonthlyPlan, MonthlyPlanBuilder> {
  /// Necessidades, desejos e poupança, nesta ordem
  @BuiltValueField(wireName: r'groups')
  BuiltList<GroupIndicator> get groups;

  /// Soma das receitas do mês em centavos; base dos valores planejados
  @BuiltValueField(wireName: r'incomeCents')
  int get incomeCents;

  @BuiltValueField(wireName: r'month')
  String get month;

  /// Teto de gastos do mês em centavos: necessidades mais desejos planejados
  @BuiltValueField(wireName: r'spendingCeilingCents')
  int get spendingCeilingCents;

  /// Gasto em categorias sem classificação, fora dos três grupos, em centavos
  @BuiltValueField(wireName: r'unclassifiedCents')
  int get unclassifiedCents;

  MonthlyPlan._();

  factory MonthlyPlan([void updates(MonthlyPlanBuilder b)]) = _$MonthlyPlan;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MonthlyPlanBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MonthlyPlan> get serializer => _$MonthlyPlanSerializer();
}

class _$MonthlyPlanSerializer implements PrimitiveSerializer<MonthlyPlan> {
  @override
  final Iterable<Type> types = const [MonthlyPlan, _$MonthlyPlan];

  @override
  final String wireName = r'MonthlyPlan';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MonthlyPlan object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'groups';
    yield serializers.serialize(
      object.groups,
      specifiedType: const FullType(BuiltList, [FullType(GroupIndicator)]),
    );
    yield r'incomeCents';
    yield serializers.serialize(
      object.incomeCents,
      specifiedType: const FullType(int),
    );
    yield r'month';
    yield serializers.serialize(
      object.month,
      specifiedType: const FullType(String),
    );
    yield r'spendingCeilingCents';
    yield serializers.serialize(
      object.spendingCeilingCents,
      specifiedType: const FullType(int),
    );
    yield r'unclassifiedCents';
    yield serializers.serialize(
      object.unclassifiedCents,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MonthlyPlan object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MonthlyPlanBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'groups':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(GroupIndicator)]),
          ) as BuiltList<GroupIndicator>;
          result.groups.replace(valueDes);
          break;
        case r'incomeCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.incomeCents = valueDes;
          break;
        case r'month':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.month = valueDes;
          break;
        case r'spendingCeilingCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.spendingCeilingCents = valueDes;
          break;
        case r'unclassifiedCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.unclassifiedCents = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MonthlyPlan deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MonthlyPlanBuilder();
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


