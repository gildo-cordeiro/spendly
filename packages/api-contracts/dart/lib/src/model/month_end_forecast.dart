//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/forecast_shares.dart';
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/forecast_period.dart';
import 'package:spendly_api/src/model/forecast_day_total.dart';
import 'package:spendly_api/src/model/forecast_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'month_end_forecast.g.dart';

/// MonthEndForecast
///
/// Properties:
/// * [balanceCents] - Saldo previsto no fim do mês: receitas menos gasto e o que ainda vence; negativo se faltar
/// * [dailyTotals] - Total do que vence em cada dia, em ordem de data
/// * [incomeCents] - Receitas do mês, em centavos
/// * [overdueCents] - Parcelas deste mês vencidas antes de hoje e ainda não pagas, em centavos; zero em outros meses. Já estão dentro de spentCents, então o saldo previsto não muda: é só informativo
/// * [periods] - O que ainda vence, cortado pelo primeiro dia de salário do mês (antes, no dia e depois); períodos sem lançamento não aparecem. Se o salário já passou, um período só até o fim do mês
/// * [shares] 
/// * [spentCents] - Parcelas do mês já pagas ou vencidas até hoje, em centavos
/// * [transfersCents] - Transferências líquidas do mês para metas, em centavos
/// * [upcoming] - O que ainda vence no mês, em ordem de data
/// * [upcomingFixedCents] - Despesas fixas pendentes que ainda vencem no mês, em centavos
/// * [upcomingInstallmentsCents] - Parcelas pendentes que ainda vencem no mês, exceto as de despesas fixas, em centavos
/// * [upcomingTotalCents] - Soma do que ainda vence no mês, em centavos
@BuiltValue()
abstract class MonthEndForecast implements Built<MonthEndForecast, MonthEndForecastBuilder> {
  /// Saldo previsto no fim do mês: receitas menos gasto e o que ainda vence; negativo se faltar
  @BuiltValueField(wireName: r'balanceCents')
  int get balanceCents;

  /// Total do que vence em cada dia, em ordem de data
  @BuiltValueField(wireName: r'dailyTotals')
  BuiltList<ForecastDayTotal> get dailyTotals;

  /// Receitas do mês, em centavos
  @BuiltValueField(wireName: r'incomeCents')
  int get incomeCents;

  /// Parcelas deste mês vencidas antes de hoje e ainda não pagas, em centavos; zero em outros meses. Já estão dentro de spentCents, então o saldo previsto não muda: é só informativo
  @BuiltValueField(wireName: r'overdueCents')
  int get overdueCents;

  /// O que ainda vence, cortado pelo primeiro dia de salário do mês (antes, no dia e depois); períodos sem lançamento não aparecem. Se o salário já passou, um período só até o fim do mês
  @BuiltValueField(wireName: r'periods')
  BuiltList<ForecastPeriod> get periods;

  @BuiltValueField(wireName: r'shares')
  ForecastShares get shares;

  /// Parcelas do mês já pagas ou vencidas até hoje, em centavos
  @BuiltValueField(wireName: r'spentCents')
  int get spentCents;

  /// Transferências líquidas do mês para metas, em centavos
  @BuiltValueField(wireName: r'transfersCents')
  int get transfersCents;

  /// O que ainda vence no mês, em ordem de data
  @BuiltValueField(wireName: r'upcoming')
  BuiltList<ForecastItem> get upcoming;

  /// Despesas fixas pendentes que ainda vencem no mês, em centavos
  @BuiltValueField(wireName: r'upcomingFixedCents')
  int get upcomingFixedCents;

  /// Parcelas pendentes que ainda vencem no mês, exceto as de despesas fixas, em centavos
  @BuiltValueField(wireName: r'upcomingInstallmentsCents')
  int get upcomingInstallmentsCents;

  /// Soma do que ainda vence no mês, em centavos
  @BuiltValueField(wireName: r'upcomingTotalCents')
  int get upcomingTotalCents;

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
    yield r'dailyTotals';
    yield serializers.serialize(
      object.dailyTotals,
      specifiedType: const FullType(BuiltList, [FullType(ForecastDayTotal)]),
    );
    yield r'incomeCents';
    yield serializers.serialize(
      object.incomeCents,
      specifiedType: const FullType(int),
    );
    yield r'overdueCents';
    yield serializers.serialize(
      object.overdueCents,
      specifiedType: const FullType(int),
    );
    yield r'periods';
    yield serializers.serialize(
      object.periods,
      specifiedType: const FullType(BuiltList, [FullType(ForecastPeriod)]),
    );
    yield r'shares';
    yield serializers.serialize(
      object.shares,
      specifiedType: const FullType(ForecastShares),
    );
    yield r'spentCents';
    yield serializers.serialize(
      object.spentCents,
      specifiedType: const FullType(int),
    );
    yield r'transfersCents';
    yield serializers.serialize(
      object.transfersCents,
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
    yield r'upcomingTotalCents';
    yield serializers.serialize(
      object.upcomingTotalCents,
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
        case r'dailyTotals':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ForecastDayTotal)]),
          ) as BuiltList<ForecastDayTotal>;
          result.dailyTotals.replace(valueDes);
          break;
        case r'incomeCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.incomeCents = valueDes;
          break;
        case r'overdueCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.overdueCents = valueDes;
          break;
        case r'periods':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ForecastPeriod)]),
          ) as BuiltList<ForecastPeriod>;
          result.periods.replace(valueDes);
          break;
        case r'shares':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ForecastShares),
          ) as ForecastShares;
          result.shares.replace(valueDes);
          break;
        case r'spentCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.spentCents = valueDes;
          break;
        case r'transfersCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.transfersCents = valueDes;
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
        case r'upcomingTotalCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.upcomingTotalCents = valueDes;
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


