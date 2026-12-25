//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/forecast_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'month_end_forecast.g.dart';

/// MonthEndForecast
///
/// Properties:
/// * [balanceCents] - Saldo previsto no fim do mês: receitas menos gasto e o que ainda vence; negativo se faltar
/// * [incomeCents] - Receitas do mês, em centavos
/// * [spentCents] - Parcelas do mês já pagas ou vencidas até hoje, em centavos
/// * [upcoming] - O que ainda vence no mês, em ordem de data
/// * [upcomingFixedCents] - Despesas fixas pendentes que ainda vencem no mês, em centavos
/// * [upcomingInstallmentsCents] - Parcelas pendentes que ainda vencem no mês, exceto as de despesas fixas, em centavos
@BuiltValue()
abstract class MonthEndForecast implements Built<MonthEndForecast, MonthEndForecastBuilder> {
  /// Saldo previsto no fim do mês: receitas menos gasto e o que ainda vence; negativo se faltar
  @BuiltValueField(wireName: r'balanceCents')
  int get balanceCents;

  /// Receitas do mês, em centavos
  @BuiltValueField(wireName: r'incomeCents')
  int get incomeCents;

  /// Parcelas do mês já pagas ou vencidas até hoje, em centavos
  @BuiltValueField(wireName: r'spentCents')
  int get spentCents;

  /// O que ainda vence no mês, em ordem de data
  @BuiltValueField(wireName: r'upcoming')
  BuiltList<ForecastItem> get upcoming;

  /// Despesas fixas pendentes que ainda vencem no mês, em centavos
  @BuiltValueField(wireName: r'upcomingFixedCents')
  int get upcomingFixedCents;

  /// Parcelas pendentes que ainda vencem no mês, exceto as de despesas fixas, em centavos
  @BuiltValueField(wireName: r'upcomingInstallmentsCents')
  int get upcomingInstallmentsCents;

  MonthEndForecast._();

  factory MonthEndForecast([void updates(MonthEndForecastBuilder b)]) = _$MonthEndForecast;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MonthEndForecastBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MonthEndForecast> get serializer => _$MonthEndForecastSerializer();
}

class _$MonthEndForecastSerializer implements PrimitiveSerializer<MonthEndForecast> {
  @override
  final Iterable<Type> types = const [MonthEndForecast, _$MonthEndForecast];

  @override
  final String wireName = r'MonthEndForecast';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MonthEndForecast object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'balanceCents';
    yield serializers.serialize(
      object.balanceCents,
      specifiedType: const FullType(int),
    );
    yield r'incomeCents';
    yield serializers.serialize(
      object.incomeCents,
      specifiedType: const FullType(int),
    );
    yield r'spentCents';
    yield serializers.serialize(
      object.spentCents,
      specifiedType: const FullType(int),
    );
    yield r'upcoming';
    yield serializers.serialize(
      object.upcoming,
      specifiedType: const FullType(BuiltList, [FullType(ForecastItem)]),
    );
    yield r'upcomingFixedCents';
    yield serializers.serialize(
      object.upcomingFixedCents,
      specifiedType: const FullType(int),
    );
    yield r'upcomingInstallmentsCents';
    yield serializers.serialize(
      object.upcomingInstallmentsCents,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MonthEndForecast object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MonthEndForecastBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'balanceCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.balanceCents = valueDes;
          break;
        case r'incomeCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.incomeCents = valueDes;
          break;
        case r'spentCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.spentCents = valueDes;
          break;
        case r'upcoming':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ForecastItem)]),
          ) as BuiltList<ForecastItem>;
          result.upcoming.replace(valueDes);
          break;
        case r'upcomingFixedCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.upcomingFixedCents = valueDes;
          break;
        case r'upcomingInstallmentsCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.upcomingInstallmentsCents = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MonthEndForecast deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MonthEndForecastBuilder();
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


