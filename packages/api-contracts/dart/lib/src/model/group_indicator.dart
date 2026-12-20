//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'group_indicator.g.dart';

/// GroupIndicator
///
/// Properties:
/// * [basisPoints] - Percentual do grupo em pontos-base (10000 = 100%)
/// * [budgetGroup] - Grupo do método 50/30/20: necessidades, desejos, poupança ou ainda sem classificação
/// * [plannedCents] - Valor planejado em centavos; o resto da divisão fica nas necessidades
/// * [remainingCents] - Planejado menos usado em centavos; negativo quando estourou
/// * [status] - ON_TRACK até 80% usado, NEAR_LIMIT de 80% a 100%, EXCEEDED acima do planejado
/// * [usedBasisPoints] - Parte do planejado usada em pontos-base (10000 = 100%); 0 se o planejado é zero
/// * [usedCents] - Gasto do grupo no mês em centavos, só parcelas que vencem no mês
@BuiltValue()
abstract class GroupIndicator implements Built<GroupIndicator, GroupIndicatorBuilder> {
  /// Percentual do grupo em pontos-base (10000 = 100%)
  @BuiltValueField(wireName: r'basisPoints')
  int get basisPoints;

  /// Grupo do método 50/30/20: necessidades, desejos, poupança ou ainda sem classificação
  @BuiltValueField(wireName: r'budgetGroup')
  GroupIndicatorBudgetGroupEnum get budgetGroup;
  // enum budgetGroupEnum {  NEEDS,  WANTS,  SAVINGS,  UNCLASSIFIED,  };

  /// Valor planejado em centavos; o resto da divisão fica nas necessidades
  @BuiltValueField(wireName: r'plannedCents')
  int get plannedCents;

  /// Planejado menos usado em centavos; negativo quando estourou
  @BuiltValueField(wireName: r'remainingCents')
  int get remainingCents;

  /// ON_TRACK até 80% usado, NEAR_LIMIT de 80% a 100%, EXCEEDED acima do planejado
  @BuiltValueField(wireName: r'status')
  GroupIndicatorStatusEnum get status;
  // enum statusEnum {  ON_TRACK,  NEAR_LIMIT,  EXCEEDED,  };

  /// Parte do planejado usada em pontos-base (10000 = 100%); 0 se o planejado é zero
  @BuiltValueField(wireName: r'usedBasisPoints')
  int get usedBasisPoints;

  /// Gasto do grupo no mês em centavos, só parcelas que vencem no mês
  @BuiltValueField(wireName: r'usedCents')
  int get usedCents;

  GroupIndicator._();

  factory GroupIndicator([void updates(GroupIndicatorBuilder b)]) = _$GroupIndicator;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GroupIndicatorBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GroupIndicator> get serializer => _$GroupIndicatorSerializer();
}

class _$GroupIndicatorSerializer implements PrimitiveSerializer<GroupIndicator> {
  @override
  final Iterable<Type> types = const [GroupIndicator, _$GroupIndicator];

  @override
  final String wireName = r'GroupIndicator';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GroupIndicator object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'basisPoints';
    yield serializers.serialize(
      object.basisPoints,
      specifiedType: const FullType(int),
    );
    yield r'budgetGroup';
    yield serializers.serialize(
      object.budgetGroup,
      specifiedType: const FullType(GroupIndicatorBudgetGroupEnum),
    );
    yield r'plannedCents';
    yield serializers.serialize(
      object.plannedCents,
      specifiedType: const FullType(int),
    );
    yield r'remainingCents';
    yield serializers.serialize(
      object.remainingCents,
      specifiedType: const FullType(int),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(GroupIndicatorStatusEnum),
    );
    yield r'usedBasisPoints';
    yield serializers.serialize(
      object.usedBasisPoints,
      specifiedType: const FullType(int),
    );
    yield r'usedCents';
    yield serializers.serialize(
      object.usedCents,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    GroupIndicator object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GroupIndicatorBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'basisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.basisPoints = valueDes;
          break;
        case r'budgetGroup':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(GroupIndicatorBudgetGroupEnum),
          ) as GroupIndicatorBudgetGroupEnum;
          result.budgetGroup = valueDes;
          break;
        case r'plannedCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.plannedCents = valueDes;
          break;
        case r'remainingCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.remainingCents = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(GroupIndicatorStatusEnum),
          ) as GroupIndicatorStatusEnum;
          result.status = valueDes;
          break;
        case r'usedBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.usedBasisPoints = valueDes;
          break;
        case r'usedCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.usedCents = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  GroupIndicator deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GroupIndicatorBuilder();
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


/// Grupo do método 50/30/20: necessidades, desejos, poupança ou ainda sem classificação
class GroupIndicatorBudgetGroupEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NEEDS')
  static const GroupIndicatorBudgetGroupEnum NEEDS = _$groupIndicatorBudgetGroupEnum_NEEDS;
  @BuiltValueEnumConst(wireName: r'WANTS')
  static const GroupIndicatorBudgetGroupEnum WANTS = _$groupIndicatorBudgetGroupEnum_WANTS;
  @BuiltValueEnumConst(wireName: r'SAVINGS')
  static const GroupIndicatorBudgetGroupEnum SAVINGS = _$groupIndicatorBudgetGroupEnum_SAVINGS;
  @BuiltValueEnumConst(wireName: r'UNCLASSIFIED')
  static const GroupIndicatorBudgetGroupEnum UNCLASSIFIED = _$groupIndicatorBudgetGroupEnum_UNCLASSIFIED;

  static Serializer<GroupIndicatorBudgetGroupEnum> get serializer => _$groupIndicatorBudgetGroupEnumSerializer;

  const GroupIndicatorBudgetGroupEnum._(String name): super(name);

  static BuiltSet<GroupIndicatorBudgetGroupEnum> get values => _$groupIndicatorBudgetGroupEnumValues;
  static GroupIndicatorBudgetGroupEnum valueOf(String name) => _$groupIndicatorBudgetGroupEnumValueOf(name);
}

/// ON_TRACK até 80% usado, NEAR_LIMIT de 80% a 100%, EXCEEDED acima do planejado
class GroupIndicatorStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ON_TRACK')
  static const GroupIndicatorStatusEnum ON_TRACK = _$groupIndicatorStatusEnum_ON_TRACK;
  @BuiltValueEnumConst(wireName: r'NEAR_LIMIT')
  static const GroupIndicatorStatusEnum NEAR_LIMIT = _$groupIndicatorStatusEnum_NEAR_LIMIT;
  @BuiltValueEnumConst(wireName: r'EXCEEDED')
  static const GroupIndicatorStatusEnum EXCEEDED = _$groupIndicatorStatusEnum_EXCEEDED;

  static Serializer<GroupIndicatorStatusEnum> get serializer => _$groupIndicatorStatusEnumSerializer;

  const GroupIndicatorStatusEnum._(String name): super(name);

  static BuiltSet<GroupIndicatorStatusEnum> get values => _$groupIndicatorStatusEnumValues;
  static GroupIndicatorStatusEnum valueOf(String name) => _$groupIndicatorStatusEnumValueOf(name);
}

