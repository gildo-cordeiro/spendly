//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'yield_estimate.g.dart';

/// Estimativa do rendimento líquido da reserva desde o último ajuste; não entra no saldo do mês
///
/// Properties:
/// * [cdiAnnualBasisPoints] - CDI anualizado em pontos-base (1365 = 13,65% ao ano), pela última taxa diária
/// * [cdiPercent] - Percentual do CDI usado
/// * [grossCents] - Rendimento bruto estimado, em centavos
/// * [iofCents] - IOF provisionado, em centavos
/// * [irCents] - IR provisionado, em centavos
/// * [netCents] - Rendimento líquido estimado, em centavos
/// * [ratesUpTo] - Última data com taxa publicada pelo Banco Central
/// * [sinceDate] - Data do último ajuste ao saldo real (ou do primeiro depósito)
@BuiltValue()
abstract class YieldEstimate implements Built<YieldEstimate, YieldEstimateBuilder> {
  /// CDI anualizado em pontos-base (1365 = 13,65% ao ano), pela última taxa diária
  @BuiltValueField(wireName: r'cdiAnnualBasisPoints')
  int get cdiAnnualBasisPoints;

  /// Percentual do CDI usado
  @BuiltValueField(wireName: r'cdiPercent')
  int get cdiPercent;

  /// Rendimento bruto estimado, em centavos
  @BuiltValueField(wireName: r'grossCents')
  int get grossCents;

  /// IOF provisionado, em centavos
  @BuiltValueField(wireName: r'iofCents')
  int get iofCents;

  /// IR provisionado, em centavos
  @BuiltValueField(wireName: r'irCents')
  int get irCents;

  /// Rendimento líquido estimado, em centavos
  @BuiltValueField(wireName: r'netCents')
  int get netCents;

  /// Última data com taxa publicada pelo Banco Central
  @BuiltValueField(wireName: r'ratesUpTo')
  Date get ratesUpTo;

  /// Data do último ajuste ao saldo real (ou do primeiro depósito)
  @BuiltValueField(wireName: r'sinceDate')
  Date get sinceDate;

  YieldEstimate._();

  factory YieldEstimate([void updates(YieldEstimateBuilder b)]) = _$YieldEstimate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(YieldEstimateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<YieldEstimate> get serializer => _$YieldEstimateSerializer();
}

class _$YieldEstimateSerializer implements PrimitiveSerializer<YieldEstimate> {
  @override
  final Iterable<Type> types = const [YieldEstimate, _$YieldEstimate];

  @override
  final String wireName = r'YieldEstimate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    YieldEstimate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'cdiAnnualBasisPoints';
    yield serializers.serialize(
      object.cdiAnnualBasisPoints,
      specifiedType: const FullType(int),
    );
    yield r'cdiPercent';
    yield serializers.serialize(
      object.cdiPercent,
      specifiedType: const FullType(int),
    );
    yield r'grossCents';
    yield serializers.serialize(
      object.grossCents,
      specifiedType: const FullType(int),
    );
    yield r'iofCents';
    yield serializers.serialize(
      object.iofCents,
      specifiedType: const FullType(int),
    );
    yield r'irCents';
    yield serializers.serialize(
      object.irCents,
      specifiedType: const FullType(int),
    );
    yield r'netCents';
    yield serializers.serialize(
      object.netCents,
      specifiedType: const FullType(int),
    );
    yield r'ratesUpTo';
    yield serializers.serialize(
      object.ratesUpTo,
      specifiedType: const FullType(Date),
    );
    yield r'sinceDate';
    yield serializers.serialize(
      object.sinceDate,
      specifiedType: const FullType(Date),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    YieldEstimate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required YieldEstimateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'cdiAnnualBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.cdiAnnualBasisPoints = valueDes;
          break;
        case r'cdiPercent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.cdiPercent = valueDes;
          break;
        case r'grossCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.grossCents = valueDes;
          break;
        case r'iofCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.iofCents = valueDes;
          break;
        case r'irCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.irCents = valueDes;
          break;
        case r'netCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.netCents = valueDes;
          break;
        case r'ratesUpTo':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.ratesUpTo = valueDes;
          break;
        case r'sinceDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.sinceDate = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  YieldEstimate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = YieldEstimateBuilder();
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


