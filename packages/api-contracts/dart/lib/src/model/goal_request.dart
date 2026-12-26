//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'goal_request.g.dart';

/// GoalRequest
///
/// Properties:
/// * [cdiPercent] - Quanto do CDI a caixinha da reserva rende, em %; padrão 100
/// * [deadline] - Prazo opcional
/// * [emergencyReserve] - Marca a meta como reserva de emergência (uma ativa por perfil)
/// * [name] 
/// * [reserveTargetMonths] - Meses de gastos essenciais que a reserva deve cobrir; padrão 6
/// * [targetCents] - Valor da meta em centavos; na reserva de emergência é calculado pela API e só vale sem histórico de gastos
@BuiltValue()
abstract class GoalRequest implements Built<GoalRequest, GoalRequestBuilder> {
  /// Quanto do CDI a caixinha da reserva rende, em %; padrão 100
  @BuiltValueField(wireName: r'cdiPercent')
  int? get cdiPercent;

  /// Prazo opcional
  @BuiltValueField(wireName: r'deadline')
  Date? get deadline;

  /// Marca a meta como reserva de emergência (uma ativa por perfil)
  @BuiltValueField(wireName: r'emergencyReserve')
  bool? get emergencyReserve;

  @BuiltValueField(wireName: r'name')
  String get name;

  /// Meses de gastos essenciais que a reserva deve cobrir; padrão 6
  @BuiltValueField(wireName: r'reserveTargetMonths')
  int? get reserveTargetMonths;

  /// Valor da meta em centavos; na reserva de emergência é calculado pela API e só vale sem histórico de gastos
  @BuiltValueField(wireName: r'targetCents')
  int? get targetCents;

  GoalRequest._();

  factory GoalRequest([void updates(GoalRequestBuilder b)]) = _$GoalRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GoalRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GoalRequest> get serializer => _$GoalRequestSerializer();
}

class _$GoalRequestSerializer implements PrimitiveSerializer<GoalRequest> {
  @override
  final Iterable<Type> types = const [GoalRequest, _$GoalRequest];

  @override
  final String wireName = r'GoalRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GoalRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.cdiPercent != null) {
      yield r'cdiPercent';
      yield serializers.serialize(
        object.cdiPercent,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.deadline != null) {
      yield r'deadline';
      yield serializers.serialize(
        object.deadline,
        specifiedType: const FullType.nullable(Date),
      );
    }
    if (object.emergencyReserve != null) {
      yield r'emergencyReserve';
      yield serializers.serialize(
        object.emergencyReserve,
        specifiedType: const FullType.nullable(bool),
      );
    }
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    if (object.reserveTargetMonths != null) {
      yield r'reserveTargetMonths';
      yield serializers.serialize(
        object.reserveTargetMonths,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.targetCents != null) {
      yield r'targetCents';
      yield serializers.serialize(
        object.targetCents,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    GoalRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GoalRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'cdiPercent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.cdiPercent = valueDes;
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
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.emergencyReserve = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'reserveTargetMonths':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.reserveTargetMonths = valueDes;
          break;
        case r'targetCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.targetCents = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  GoalRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GoalRequestBuilder();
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


