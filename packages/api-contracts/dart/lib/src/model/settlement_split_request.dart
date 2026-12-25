//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'settlement_split_request.g.dart';

/// SettlementSplitRequest
///
/// Properties:
/// * [customBasisPoints] - Só em CUSTOM: porcentagem de customUserId em pontos-base, de 1 a 9999 (6000 = 60%)
/// * [customUserId] - Só em CUSTOM: integrante que recebe a porcentagem de customBasisPoints (VALIDATION_FAILED se não for integrante)
/// * [effectiveFrom] - Mês (AAAA-MM) em que a regra passa a valer. Os meses anteriores mantêm a regra que tinham; um mês passado recalcula o saldo daquele mês.
/// * [mode] 
@BuiltValue()
abstract class SettlementSplitRequest implements Built<SettlementSplitRequest, SettlementSplitRequestBuilder> {
  /// Só em CUSTOM: porcentagem de customUserId em pontos-base, de 1 a 9999 (6000 = 60%)
  @BuiltValueField(wireName: r'customBasisPoints')
  int? get customBasisPoints;

  /// Só em CUSTOM: integrante que recebe a porcentagem de customBasisPoints (VALIDATION_FAILED se não for integrante)
  @BuiltValueField(wireName: r'customUserId')
  String? get customUserId;

  /// Mês (AAAA-MM) em que a regra passa a valer. Os meses anteriores mantêm a regra que tinham; um mês passado recalcula o saldo daquele mês.
  @BuiltValueField(wireName: r'effectiveFrom')
  String get effectiveFrom;

  @BuiltValueField(wireName: r'mode')
  SettlementSplitRequestModeEnum get mode;
  // enum modeEnum {  EQUAL,  INCOME,  CUSTOM,  };

  SettlementSplitRequest._();

  factory SettlementSplitRequest([void updates(SettlementSplitRequestBuilder b)]) = _$SettlementSplitRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SettlementSplitRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SettlementSplitRequest> get serializer => _$SettlementSplitRequestSerializer();
}

class _$SettlementSplitRequestSerializer implements PrimitiveSerializer<SettlementSplitRequest> {
  @override
  final Iterable<Type> types = const [SettlementSplitRequest, _$SettlementSplitRequest];

  @override
  final String wireName = r'SettlementSplitRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SettlementSplitRequest object, {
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
    yield r'effectiveFrom';
    yield serializers.serialize(
      object.effectiveFrom,
      specifiedType: const FullType(String),
    );
    yield r'mode';
    yield serializers.serialize(
      object.mode,
      specifiedType: const FullType(SettlementSplitRequestModeEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SettlementSplitRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SettlementSplitRequestBuilder result,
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
            specifiedType: const FullType(String),
          ) as String;
          result.effectiveFrom = valueDes;
          break;
        case r'mode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SettlementSplitRequestModeEnum),
          ) as SettlementSplitRequestModeEnum;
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
  SettlementSplitRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SettlementSplitRequestBuilder();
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


class SettlementSplitRequestModeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'EQUAL')
  static const SettlementSplitRequestModeEnum EQUAL = _$settlementSplitRequestModeEnum_EQUAL;
  @BuiltValueEnumConst(wireName: r'INCOME')
  static const SettlementSplitRequestModeEnum INCOME = _$settlementSplitRequestModeEnum_INCOME;
  @BuiltValueEnumConst(wireName: r'CUSTOM')
  static const SettlementSplitRequestModeEnum CUSTOM = _$settlementSplitRequestModeEnum_CUSTOM;

  static Serializer<SettlementSplitRequestModeEnum> get serializer => _$settlementSplitRequestModeEnumSerializer;

  const SettlementSplitRequestModeEnum._(String name): super(name);

  static BuiltSet<SettlementSplitRequestModeEnum> get values => _$settlementSplitRequestModeEnumValues;
  static SettlementSplitRequestModeEnum valueOf(String name) => _$settlementSplitRequestModeEnumValueOf(name);
}

