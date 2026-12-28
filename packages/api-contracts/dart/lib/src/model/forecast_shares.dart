//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'forecast_shares.g.dart';

/// Participação de cada parte no total considerado (receita, ou a soma das partes se faltar dinheiro), em pontos-base somando 10000
///
/// Properties:
/// * [balanceBasisPoints] - Saldo previsto, ou o quanto falta se for negativo
/// * [spentBasisPoints] 
/// * [transfersBasisPoints] - Guardado em metas no mês; zero quando houve retirada líquida
/// * [upcomingFixedBasisPoints] 
/// * [upcomingInstallmentsBasisPoints] 
@BuiltValue()
abstract class ForecastShares implements Built<ForecastShares, ForecastSharesBuilder> {
  /// Saldo previsto, ou o quanto falta se for negativo
  @BuiltValueField(wireName: r'balanceBasisPoints')
  int get balanceBasisPoints;

  @BuiltValueField(wireName: r'spentBasisPoints')
  int get spentBasisPoints;

  /// Guardado em metas no mês; zero quando houve retirada líquida
  @BuiltValueField(wireName: r'transfersBasisPoints')
  int get transfersBasisPoints;

  @BuiltValueField(wireName: r'upcomingFixedBasisPoints')
  int get upcomingFixedBasisPoints;

  @BuiltValueField(wireName: r'upcomingInstallmentsBasisPoints')
  int get upcomingInstallmentsBasisPoints;

  ForecastShares._();

  factory ForecastShares([void updates(ForecastSharesBuilder b)]) = _$ForecastShares;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ForecastSharesBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ForecastShares> get serializer => _$ForecastSharesSerializer();
}

class _$ForecastSharesSerializer implements PrimitiveSerializer<ForecastShares> {
  @override
  final Iterable<Type> types = const [ForecastShares, _$ForecastShares];

  @override
  final String wireName = r'ForecastShares';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ForecastShares object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'balanceBasisPoints';
    yield serializers.serialize(
      object.balanceBasisPoints,
      specifiedType: const FullType(int),
    );
    yield r'spentBasisPoints';
    yield serializers.serialize(
      object.spentBasisPoints,
      specifiedType: const FullType(int),
    );
    yield r'transfersBasisPoints';
    yield serializers.serialize(
      object.transfersBasisPoints,
      specifiedType: const FullType(int),
    );
    yield r'upcomingFixedBasisPoints';
    yield serializers.serialize(
      object.upcomingFixedBasisPoints,
      specifiedType: const FullType(int),
    );
    yield r'upcomingInstallmentsBasisPoints';
    yield serializers.serialize(
      object.upcomingInstallmentsBasisPoints,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ForecastShares object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ForecastSharesBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'balanceBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.balanceBasisPoints = valueDes;
          break;
        case r'spentBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.spentBasisPoints = valueDes;
          break;
        case r'transfersBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.transfersBasisPoints = valueDes;
          break;
        case r'upcomingFixedBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.upcomingFixedBasisPoints = valueDes;
          break;
        case r'upcomingInstallmentsBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.upcomingInstallmentsBasisPoints = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ForecastShares deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ForecastSharesBuilder();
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


