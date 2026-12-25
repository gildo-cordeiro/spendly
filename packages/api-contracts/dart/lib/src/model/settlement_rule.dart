//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'settlement_rule.g.dart';

/// Regra de divisão em vigor no mês consultado
///
/// Properties:
/// * [customBasisPoints] - Só em CUSTOM: porcentagem de customUserId em pontos-base (6000 = 60%); o outro fica com o resto
/// * [customUserId] - Só em CUSTOM: integrante que recebe a porcentagem informada
/// * [effectiveFrom] - Mês (AAAA-MM) em que a regra passou a valer; ausente quando vale a divisão padrão 50/50
/// * [mode] 
@BuiltValue()
abstract class SettlementRule implements Built<SettlementRule, SettlementRuleBuilder> {
  /// Só em CUSTOM: porcentagem de customUserId em pontos-base (6000 = 60%); o outro fica com o resto
  @BuiltValueField(wireName: r'customBasisPoints')
  int? get customBasisPoints;

  /// Só em CUSTOM: integrante que recebe a porcentagem informada
  @BuiltValueField(wireName: r'customUserId')
  String? get customUserId;

  /// Mês (AAAA-MM) em que a regra passou a valer; ausente quando vale a divisão padrão 50/50
  @BuiltValueField(wireName: r'effectiveFrom')
  String? get effectiveFrom;

  @BuiltValueField(wireName: r'mode')
  SettlementRuleModeEnum get mode;
  // enum modeEnum {  EQUAL,  INCOME,  CUSTOM,  };

  SettlementRule._();

  factory SettlementRule([void updates(SettlementRuleBuilder b)]) = _$SettlementRule;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SettlementRuleBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SettlementRule> get serializer => _$SettlementRuleSerializer();
}

class _$SettlementRuleSerializer implements PrimitiveSerializer<SettlementRule> {
  @override
  final Iterable<Type> types = const [SettlementRule, _$SettlementRule];

  @override
  final String wireName = r'SettlementRule';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SettlementRule object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.customBasisPoints != null) {
      yield r'customBasisPoints';
      yield serializers.serialize(
        object.customBasisPoints,
        specifiedType: const FullType(int),
      );
    }
    if (object.customUserId != null) {
      yield r'customUserId';
      yield serializers.serialize(
        object.customUserId,
        specifiedType: const FullType(String),
      );
    }
    if (object.effectiveFrom != null) {
      yield r'effectiveFrom';
      yield serializers.serialize(
        object.effectiveFrom,
        specifiedType: const FullType(String),
      );
    }
    yield r'mode';
    yield serializers.serialize(
      object.mode,
      specifiedType: const FullType(SettlementRuleModeEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SettlementRule object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SettlementRuleBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'customBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.customBasisPoints = valueDes;
          break;
        case r'customUserId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.customUserId = valueDes;
          break;
        case r'effectiveFrom':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.effectiveFrom = valueDes;
          break;
        case r'mode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SettlementRuleModeEnum),
          ) as SettlementRuleModeEnum;
          result.mode = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SettlementRule deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SettlementRuleBuilder();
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


class SettlementRuleModeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'EQUAL')
  static const SettlementRuleModeEnum EQUAL = _$settlementRuleModeEnum_EQUAL;
  @BuiltValueEnumConst(wireName: r'INCOME')
  static const SettlementRuleModeEnum INCOME = _$settlementRuleModeEnum_INCOME;
  @BuiltValueEnumConst(wireName: r'CUSTOM')
  static const SettlementRuleModeEnum CUSTOM = _$settlementRuleModeEnum_CUSTOM;

  static Serializer<SettlementRuleModeEnum> get serializer => _$settlementRuleModeEnumSerializer;

  const SettlementRuleModeEnum._(String name): super(name);

  static BuiltSet<SettlementRuleModeEnum> get values => _$settlementRuleModeEnumValues;
  static SettlementRuleModeEnum valueOf(String name) => _$settlementRuleModeEnumValueOf(name);
}

