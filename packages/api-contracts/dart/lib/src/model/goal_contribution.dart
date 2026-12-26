//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'goal_contribution.g.dart';

/// GoalContribution
///
/// Properties:
/// * [amountCents] - Valor em centavos: positivo é guardado, negativo é retirada
/// * [automatic] - true quando o Spendly lançou o rendimento sozinho no fim do mês
/// * [createdAt] 
/// * [date] 
/// * [id] 
/// * [kind] - Depósito, retirada ou rendimento
/// * [note] 
/// * [registeredBy] 
/// * [registeredByName] 
@BuiltValue()
abstract class GoalContribution implements Built<GoalContribution, GoalContributionBuilder> {
  /// Valor em centavos: positivo é guardado, negativo é retirada
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  /// true quando o Spendly lançou o rendimento sozinho no fim do mês
  @BuiltValueField(wireName: r'automatic')
  bool get automatic;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'id')
  String get id;

  /// Depósito, retirada ou rendimento
  @BuiltValueField(wireName: r'kind')
  GoalContributionKindEnum get kind;
  // enum kindEnum {  DEPOSIT,  WITHDRAWAL,  YIELD,  };

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'registeredBy')
  String get registeredBy;

  @BuiltValueField(wireName: r'registeredByName')
  String get registeredByName;

  GoalContribution._();

  factory GoalContribution([void updates(GoalContributionBuilder b)]) = _$GoalContribution;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GoalContributionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GoalContribution> get serializer => _$GoalContributionSerializer();
}

class _$GoalContributionSerializer implements PrimitiveSerializer<GoalContribution> {
  @override
  final Iterable<Type> types = const [GoalContribution, _$GoalContribution];

  @override
  final String wireName = r'GoalContribution';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GoalContribution object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
    yield r'automatic';
    yield serializers.serialize(
      object.automatic,
      specifiedType: const FullType(bool),
    );
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(Date),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(GoalContributionKindEnum),
    );
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'registeredBy';
    yield serializers.serialize(
      object.registeredBy,
      specifiedType: const FullType(String),
    );
    yield r'registeredByName';
    yield serializers.serialize(
      object.registeredByName,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    GoalContribution object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GoalContributionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'amountCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountCents = valueDes;
          break;
        case r'automatic':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.automatic = valueDes;
          break;
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.date = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(GoalContributionKindEnum),
          ) as GoalContributionKindEnum;
          result.kind = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'registeredBy':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.registeredBy = valueDes;
          break;
        case r'registeredByName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.registeredByName = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  GoalContribution deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GoalContributionBuilder();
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


/// Depósito, retirada ou rendimento
class GoalContributionKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'DEPOSIT')
  static const GoalContributionKindEnum DEPOSIT = _$goalContributionKindEnum_DEPOSIT;
  @BuiltValueEnumConst(wireName: r'WITHDRAWAL')
  static const GoalContributionKindEnum WITHDRAWAL = _$goalContributionKindEnum_WITHDRAWAL;
  @BuiltValueEnumConst(wireName: r'YIELD')
  static const GoalContributionKindEnum YIELD = _$goalContributionKindEnum_YIELD;

  static Serializer<GoalContributionKindEnum> get serializer => _$goalContributionKindEnumSerializer;

  const GoalContributionKindEnum._(String name): super(name);

  static BuiltSet<GoalContributionKindEnum> get values => _$goalContributionKindEnumValues;
  static GoalContributionKindEnum valueOf(String name) => _$goalContributionKindEnumValueOf(name);
}

