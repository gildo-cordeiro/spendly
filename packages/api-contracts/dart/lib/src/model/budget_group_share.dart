//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'budget_group_share.g.dart';

/// BudgetGroupShare
///
/// Properties:
/// * [budgetGroup] - Grupo do método 50/30/20: necessidades, desejos, poupança ou ainda sem classificação
/// * [shareBasisPoints] - Participação no total do mês em pontos-base (10000 = 100%); as participações da lista somam 10000
/// * [totalCents] 
@BuiltValue()
abstract class BudgetGroupShare implements Built<BudgetGroupShare, BudgetGroupShareBuilder> {
  /// Grupo do método 50/30/20: necessidades, desejos, poupança ou ainda sem classificação
  @BuiltValueField(wireName: r'budgetGroup')
  BudgetGroupShareBudgetGroupEnum get budgetGroup;
  // enum budgetGroupEnum {  NEEDS,  WANTS,  SAVINGS,  UNCLASSIFIED,  };

  /// Participação no total do mês em pontos-base (10000 = 100%); as participações da lista somam 10000
  @BuiltValueField(wireName: r'shareBasisPoints')
  int get shareBasisPoints;

  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  BudgetGroupShare._();

  factory BudgetGroupShare([void updates(BudgetGroupShareBuilder b)]) = _$BudgetGroupShare;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BudgetGroupShareBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BudgetGroupShare> get serializer => _$BudgetGroupShareSerializer();
}

class _$BudgetGroupShareSerializer implements PrimitiveSerializer<BudgetGroupShare> {
  @override
  final Iterable<Type> types = const [BudgetGroupShare, _$BudgetGroupShare];

  @override
  final String wireName = r'BudgetGroupShare';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BudgetGroupShare object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'budgetGroup';
    yield serializers.serialize(
      object.budgetGroup,
      specifiedType: const FullType(BudgetGroupShareBudgetGroupEnum),
    );
    yield r'shareBasisPoints';
    yield serializers.serialize(
      object.shareBasisPoints,
      specifiedType: const FullType(int),
    );
    yield r'totalCents';
    yield serializers.serialize(
      object.totalCents,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BudgetGroupShare object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BudgetGroupShareBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'budgetGroup':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BudgetGroupShareBudgetGroupEnum),
          ) as BudgetGroupShareBudgetGroupEnum;
          result.budgetGroup = valueDes;
          break;
        case r'shareBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.shareBasisPoints = valueDes;
          break;
        case r'totalCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.totalCents = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BudgetGroupShare deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BudgetGroupShareBuilder();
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
class BudgetGroupShareBudgetGroupEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NEEDS')
  static const BudgetGroupShareBudgetGroupEnum NEEDS = _$budgetGroupShareBudgetGroupEnum_NEEDS;
  @BuiltValueEnumConst(wireName: r'WANTS')
  static const BudgetGroupShareBudgetGroupEnum WANTS = _$budgetGroupShareBudgetGroupEnum_WANTS;
  @BuiltValueEnumConst(wireName: r'SAVINGS')
  static const BudgetGroupShareBudgetGroupEnum SAVINGS = _$budgetGroupShareBudgetGroupEnum_SAVINGS;
  @BuiltValueEnumConst(wireName: r'UNCLASSIFIED')
  static const BudgetGroupShareBudgetGroupEnum UNCLASSIFIED = _$budgetGroupShareBudgetGroupEnum_UNCLASSIFIED;

  static Serializer<BudgetGroupShareBudgetGroupEnum> get serializer => _$budgetGroupShareBudgetGroupEnumSerializer;

  const BudgetGroupShareBudgetGroupEnum._(String name): super(name);

  static BuiltSet<BudgetGroupShareBudgetGroupEnum> get values => _$budgetGroupShareBudgetGroupEnumValues;
  static BudgetGroupShareBudgetGroupEnum valueOf(String name) => _$budgetGroupShareBudgetGroupEnumValueOf(name);
}

