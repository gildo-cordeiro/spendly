//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/yield_estimate.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'goal.g.dart';

/// Goal
///
/// Properties:
/// * [archived] 
/// * [cdiPercent] - Quanto do CDI a caixinha rende, em %; só na reserva
/// * [coverageMonthsHundredths] - Meses de gastos essenciais cobertos pelo guardado, em centésimos (340 = 3,4 meses); só na reserva
/// * [createdAt] 
/// * [deadline] 
/// * [emergencyReserve] - Marca a reserva de emergência do perfil
/// * [id] 
/// * [monthlyEssentialCents] - Gastos essenciais mensais (média dos últimos 3 meses com gasto), em centavos; só na reserva
/// * [name] 
/// * [progressBasisPoints] - Progresso em pontos-base (10000 = 100%), limitado a 10000
/// * [remainingCents] - Quanto falta para a meta, em centavos (0 quando atingida)
/// * [reserveTargetMonths] - Meses de gastos essenciais que a reserva deve cobrir
/// * [savedCents] - Soma dos aportes menos as retiradas, em centavos
/// * [status] 
/// * [targetCents] - Valor da meta em centavos; na reserva de emergência é meses de alvo vezes os gastos essenciais mensais
/// * [yieldEstimate] - Rendimento estimado; só na reserva e quando há taxas do CDI
@BuiltValue()
abstract class Goal implements Built<Goal, GoalBuilder> {
  @BuiltValueField(wireName: r'archived')
  bool get archived;

  /// Quanto do CDI a caixinha rende, em %; só na reserva
  @BuiltValueField(wireName: r'cdiPercent')
  int? get cdiPercent;

  /// Meses de gastos essenciais cobertos pelo guardado, em centésimos (340 = 3,4 meses); só na reserva
  @BuiltValueField(wireName: r'coverageMonthsHundredths')
  int? get coverageMonthsHundredths;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'deadline')
  Date? get deadline;

  /// Marca a reserva de emergência do perfil
  @BuiltValueField(wireName: r'emergencyReserve')
  bool get emergencyReserve;

  @BuiltValueField(wireName: r'id')
  String get id;

  /// Gastos essenciais mensais (média dos últimos 3 meses com gasto), em centavos; só na reserva
  @BuiltValueField(wireName: r'monthlyEssentialCents')
  int? get monthlyEssentialCents;

  @BuiltValueField(wireName: r'name')
  String get name;

  /// Progresso em pontos-base (10000 = 100%), limitado a 10000
  @BuiltValueField(wireName: r'progressBasisPoints')
  int get progressBasisPoints;

  /// Quanto falta para a meta, em centavos (0 quando atingida)
  @BuiltValueField(wireName: r'remainingCents')
  int get remainingCents;

  /// Meses de gastos essenciais que a reserva deve cobrir
  @BuiltValueField(wireName: r'reserveTargetMonths')
  int? get reserveTargetMonths;

  /// Soma dos aportes menos as retiradas, em centavos
  @BuiltValueField(wireName: r'savedCents')
  int get savedCents;

  @BuiltValueField(wireName: r'status')
  GoalStatusEnum get status;
  // enum statusEnum {  IN_PROGRESS,  ACHIEVED,  OVERDUE,  };

  /// Valor da meta em centavos; na reserva de emergência é meses de alvo vezes os gastos essenciais mensais
  @BuiltValueField(wireName: r'targetCents')
  int get targetCents;

  /// Rendimento estimado; só na reserva e quando há taxas do CDI
  @BuiltValueField(wireName: r'yieldEstimate')
  YieldEstimate? get yieldEstimate;

  Goal._();

  factory Goal([void updates(GoalBuilder b)]) = _$Goal;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GoalBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Goal> get serializer => _$GoalSerializer();
}

class _$GoalSerializer implements PrimitiveSerializer<Goal> {
  @override
  final Iterable<Type> types = const [Goal, _$Goal];

  @override
  final String wireName = r'Goal';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Goal object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'archived';
    yield serializers.serialize(
      object.archived,
      specifiedType: const FullType(bool),
    );
    if (object.cdiPercent != null) {
      yield r'cdiPercent';
      yield serializers.serialize(
        object.cdiPercent,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.coverageMonthsHundredths != null) {
      yield r'coverageMonthsHundredths';
      yield serializers.serialize(
        object.coverageMonthsHundredths,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    if (object.deadline != null) {
      yield r'deadline';
      yield serializers.serialize(
        object.deadline,
        specifiedType: const FullType.nullable(Date),
      );
    }
    yield r'emergencyReserve';
    yield serializers.serialize(
      object.emergencyReserve,
      specifiedType: const FullType(bool),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    if (object.monthlyEssentialCents != null) {
      yield r'monthlyEssentialCents';
      yield serializers.serialize(
        object.monthlyEssentialCents,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'progressBasisPoints';
    yield serializers.serialize(
      object.progressBasisPoints,
      specifiedType: const FullType(int),
    );
    yield r'remainingCents';
    yield serializers.serialize(
      object.remainingCents,
      specifiedType: const FullType(int),
    );
    if (object.reserveTargetMonths != null) {
      yield r'reserveTargetMonths';
      yield serializers.serialize(
        object.reserveTargetMonths,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'savedCents';
    yield serializers.serialize(
      object.savedCents,
      specifiedType: const FullType(int),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(GoalStatusEnum),
    );
    yield r'targetCents';
    yield serializers.serialize(
      object.targetCents,
      specifiedType: const FullType(int),
    );
    if (object.yieldEstimate != null) {
      yield r'yieldEstimate';
      yield serializers.serialize(
        object.yieldEstimate,
        specifiedType: const FullType(YieldEstimate),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    Goal object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GoalBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'archived':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.archived = valueDes;
          break;
        case r'cdiPercent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.cdiPercent = valueDes;
          break;
        case r'coverageMonthsHundredths':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.coverageMonthsHundredths = valueDes;
          break;
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'deadline':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.deadline = valueDes;
          break;
        case r'emergencyReserve':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.emergencyReserve = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'monthlyEssentialCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.monthlyEssentialCents = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'progressBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.progressBasisPoints = valueDes;
          break;
        case r'remainingCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.remainingCents = valueDes;
          break;
        case r'reserveTargetMonths':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.reserveTargetMonths = valueDes;
          break;
        case r'savedCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.savedCents = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(GoalStatusEnum),
          ) as GoalStatusEnum;
          result.status = valueDes;
          break;
        case r'targetCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.targetCents = valueDes;
          break;
        case r'yieldEstimate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(YieldEstimate),
          ) as YieldEstimate?;
          if (valueDes == null) continue;
          result.yieldEstimate.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Goal deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GoalBuilder();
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


class GoalStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'IN_PROGRESS')
  static const GoalStatusEnum IN_PROGRESS = _$goalStatusEnum_IN_PROGRESS;
  @BuiltValueEnumConst(wireName: r'ACHIEVED')
  static const GoalStatusEnum ACHIEVED = _$goalStatusEnum_ACHIEVED;
  @BuiltValueEnumConst(wireName: r'OVERDUE')
  static const GoalStatusEnum OVERDUE = _$goalStatusEnum_OVERDUE;

  static Serializer<GoalStatusEnum> get serializer => _$goalStatusEnumSerializer;

  const GoalStatusEnum._(String name): super(name);

  static BuiltSet<GoalStatusEnum> get values => _$goalStatusEnumValues;
  static GoalStatusEnum valueOf(String name) => _$goalStatusEnumValueOf(name);
}

