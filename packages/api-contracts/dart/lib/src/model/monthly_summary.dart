//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/month_end_forecast.dart';
import 'package:spendly_api/src/model/registrant_share.dart';
import 'package:spendly_api/src/model/budget_status.dart';
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/next_month_installments.dart';
import 'package:spendly_api/src/model/upcoming_installment.dart';
import 'package:spendly_api/src/model/budget_group_share.dart';
import 'package:spendly_api/src/model/category_share.dart';
import 'package:spendly_api/src/model/next_month_recurring.dart';
import 'package:spendly_api/src/model/spendable.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'monthly_summary.g.dart';

/// MonthlySummary
///
/// Properties:
/// * [availableBalanceCents] - Receitas do mês menos despesas e transferências para metas, em centavos, sem somar meses anteriores; negativo quando as despesas passam das receitas; nulo quando o controle de receitas está desligado
/// * [budget] - Teto de gastos do mês (necessidades mais desejos do 50/30/20 sobre as receitas do mês) com saldo e percentual usado; nulo quando o mês não tem receitas
/// * [byBudgetGroup] - Os quatro grupos do 50/30/20, sempre presentes
/// * [byCategory] - Categorias com gasto no mês, da maior para a menor
/// * [byRegistrant] - Quanto cada pessoa registrou no mês, da maior para a menor; cada despesa conta uma vez
/// * [committedCents] - Parcelas pendentes mais despesas fixas do mês seguinte, em centavos; é previsão, não saldo
/// * [forecast] - Previsão de fechamento do mês com o que já está lançado; compras novas ainda vão reduzir o saldo
/// * [incomeCents] - Soma das receitas cujo mês de referência é o do resumo, em centavos; nulo quando o controle de receitas está desligado
/// * [month] 
/// * [nextMonth] 
/// * [nextMonthInstallments] - Parcelas pendentes de compras parceladas que vencem no mês seguinte ao do resumo
/// * [nextMonthRecurring] - Despesas fixas ativas previstas para o mês seguinte, pelo valor integral
/// * [paidCents] - Parte do total já marcada como paga, em centavos
/// * [pendingCents] - Parte do total ainda pendente, em centavos
/// * [previousMonth] 
/// * [spendable] - Quanto pode gastar até o próximo salário; só no perfil Casal, no mês corrente e depois de informado o saldo da conta
/// * [spendableSetupPending] - Verdadeiro quando o Casal, no mês corrente, ainda não informou o saldo da conta
/// * [totalCents] - Soma das parcelas que vencem no mês, em centavos
/// * [transfersCents] - Transferências líquidas do mês para metas, em centavos: positivo é guardado, negativo é retirado. Mexem no saldo, mas não são despesa nem receita
/// * [upcomingInstallments] - Até 10 parcelas pendentes de compras parceladas que vencem depois do mês
@BuiltValue()
abstract class MonthlySummary implements Built<MonthlySummary, MonthlySummaryBuilder> {
  /// Receitas do mês menos despesas e transferências para metas, em centavos, sem somar meses anteriores; negativo quando as despesas passam das receitas; nulo quando o controle de receitas está desligado
  @BuiltValueField(wireName: r'availableBalanceCents')
  int? get availableBalanceCents;

  /// Teto de gastos do mês (necessidades mais desejos do 50/30/20 sobre as receitas do mês) com saldo e percentual usado; nulo quando o mês não tem receitas
  @BuiltValueField(wireName: r'budget')
  BudgetStatus? get budget;

  /// Os quatro grupos do 50/30/20, sempre presentes
  @BuiltValueField(wireName: r'byBudgetGroup')
  BuiltList<BudgetGroupShare> get byBudgetGroup;

  /// Categorias com gasto no mês, da maior para a menor
  @BuiltValueField(wireName: r'byCategory')
  BuiltList<CategoryShare> get byCategory;

  /// Quanto cada pessoa registrou no mês, da maior para a menor; cada despesa conta uma vez
  @BuiltValueField(wireName: r'byRegistrant')
  BuiltList<RegistrantShare> get byRegistrant;

  /// Parcelas pendentes mais despesas fixas do mês seguinte, em centavos; é previsão, não saldo
  @BuiltValueField(wireName: r'committedCents')
  int get committedCents;

  /// Previsão de fechamento do mês com o que já está lançado; compras novas ainda vão reduzir o saldo
  @BuiltValueField(wireName: r'forecast')
  MonthEndForecast get forecast;

  /// Soma das receitas cujo mês de referência é o do resumo, em centavos; nulo quando o controle de receitas está desligado
  @BuiltValueField(wireName: r'incomeCents')
  int? get incomeCents;

  @BuiltValueField(wireName: r'month')
  String get month;

  @BuiltValueField(wireName: r'nextMonth')
  String get nextMonth;

  /// Parcelas pendentes de compras parceladas que vencem no mês seguinte ao do resumo
  @BuiltValueField(wireName: r'nextMonthInstallments')
  NextMonthInstallments get nextMonthInstallments;

  /// Despesas fixas ativas previstas para o mês seguinte, pelo valor integral
  @BuiltValueField(wireName: r'nextMonthRecurring')
  NextMonthRecurring get nextMonthRecurring;

  /// Parte do total já marcada como paga, em centavos
  @BuiltValueField(wireName: r'paidCents')
  int get paidCents;

  /// Parte do total ainda pendente, em centavos
  @BuiltValueField(wireName: r'pendingCents')
  int get pendingCents;

  @BuiltValueField(wireName: r'previousMonth')
  String get previousMonth;

  /// Quanto pode gastar até o próximo salário; só no perfil Casal, no mês corrente e depois de informado o saldo da conta
  @BuiltValueField(wireName: r'spendable')
  Spendable? get spendable;

  /// Verdadeiro quando o Casal, no mês corrente, ainda não informou o saldo da conta
  @BuiltValueField(wireName: r'spendableSetupPending')
  bool get spendableSetupPending;

  /// Soma das parcelas que vencem no mês, em centavos
  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  /// Transferências líquidas do mês para metas, em centavos: positivo é guardado, negativo é retirado. Mexem no saldo, mas não são despesa nem receita
  @BuiltValueField(wireName: r'transfersCents')
  int get transfersCents;

  /// Até 10 parcelas pendentes de compras parceladas que vencem depois do mês
  @BuiltValueField(wireName: r'upcomingInstallments')
  BuiltList<UpcomingInstallment> get upcomingInstallments;

  MonthlySummary._();

  factory MonthlySummary([void updates(MonthlySummaryBuilder b)]) = _$MonthlySummary;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MonthlySummaryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MonthlySummary> get serializer => _$MonthlySummarySerializer();
}

class _$MonthlySummarySerializer implements PrimitiveSerializer<MonthlySummary> {
  @override
  final Iterable<Type> types = const [MonthlySummary, _$MonthlySummary];

  @override
  final String wireName = r'MonthlySummary';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MonthlySummary object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.availableBalanceCents != null) {
      yield r'availableBalanceCents';
      yield serializers.serialize(
        object.availableBalanceCents,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.budget != null) {
      yield r'budget';
      yield serializers.serialize(
        object.budget,
        specifiedType: const FullType(BudgetStatus),
      );
    }
    yield r'byBudgetGroup';
    yield serializers.serialize(
      object.byBudgetGroup,
      specifiedType: const FullType(BuiltList, [FullType(BudgetGroupShare)]),
    );
    yield r'byCategory';
    yield serializers.serialize(
      object.byCategory,
      specifiedType: const FullType(BuiltList, [FullType(CategoryShare)]),
    );
    yield r'byRegistrant';
    yield serializers.serialize(
      object.byRegistrant,
      specifiedType: const FullType(BuiltList, [FullType(RegistrantShare)]),
    );
    yield r'committedCents';
    yield serializers.serialize(
      object.committedCents,
      specifiedType: const FullType(int),
    );
    yield r'forecast';
    yield serializers.serialize(
      object.forecast,
      specifiedType: const FullType(MonthEndForecast),
    );
    if (object.incomeCents != null) {
      yield r'incomeCents';
      yield serializers.serialize(
        object.incomeCents,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'month';
    yield serializers.serialize(
      object.month,
      specifiedType: const FullType(String),
    );
    yield r'nextMonth';
    yield serializers.serialize(
      object.nextMonth,
      specifiedType: const FullType(String),
    );
    yield r'nextMonthInstallments';
    yield serializers.serialize(
      object.nextMonthInstallments,
      specifiedType: const FullType(NextMonthInstallments),
    );
    yield r'nextMonthRecurring';
    yield serializers.serialize(
      object.nextMonthRecurring,
      specifiedType: const FullType(NextMonthRecurring),
    );
    yield r'paidCents';
    yield serializers.serialize(
      object.paidCents,
      specifiedType: const FullType(int),
    );
    yield r'pendingCents';
    yield serializers.serialize(
      object.pendingCents,
      specifiedType: const FullType(int),
    );
    yield r'previousMonth';
    yield serializers.serialize(
      object.previousMonth,
      specifiedType: const FullType(String),
    );
    if (object.spendable != null) {
      yield r'spendable';
      yield serializers.serialize(
        object.spendable,
        specifiedType: const FullType(Spendable),
      );
    }
    yield r'spendableSetupPending';
    yield serializers.serialize(
      object.spendableSetupPending,
      specifiedType: const FullType(bool),
    );
    yield r'totalCents';
    yield serializers.serialize(
      object.totalCents,
      specifiedType: const FullType(int),
    );
    yield r'transfersCents';
    yield serializers.serialize(
      object.transfersCents,
      specifiedType: const FullType(int),
    );
    yield r'upcomingInstallments';
    yield serializers.serialize(
      object.upcomingInstallments,
      specifiedType: const FullType(BuiltList, [FullType(UpcomingInstallment)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MonthlySummary object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MonthlySummaryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'availableBalanceCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.availableBalanceCents = valueDes;
          break;
        case r'budget':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BudgetStatus),
          ) as BudgetStatus?;
          if (valueDes == null) continue;
          result.budget.replace(valueDes);
          break;
        case r'byBudgetGroup':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(BudgetGroupShare)]),
          ) as BuiltList<BudgetGroupShare>;
          result.byBudgetGroup.replace(valueDes);
          break;
        case r'byCategory':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CategoryShare)]),
          ) as BuiltList<CategoryShare>;
          result.byCategory.replace(valueDes);
          break;
        case r'byRegistrant':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(RegistrantShare)]),
          ) as BuiltList<RegistrantShare>;
          result.byRegistrant.replace(valueDes);
          break;
        case r'committedCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.committedCents = valueDes;
          break;
        case r'forecast':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MonthEndForecast),
          ) as MonthEndForecast;
          result.forecast.replace(valueDes);
          break;
        case r'incomeCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.incomeCents = valueDes;
          break;
        case r'month':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.month = valueDes;
          break;
        case r'nextMonth':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.nextMonth = valueDes;
          break;
        case r'nextMonthInstallments':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(NextMonthInstallments),
          ) as NextMonthInstallments;
          result.nextMonthInstallments.replace(valueDes);
          break;
        case r'nextMonthRecurring':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(NextMonthRecurring),
          ) as NextMonthRecurring;
          result.nextMonthRecurring.replace(valueDes);
          break;
        case r'paidCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.paidCents = valueDes;
          break;
        case r'pendingCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.pendingCents = valueDes;
          break;
        case r'previousMonth':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.previousMonth = valueDes;
          break;
        case r'spendable':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Spendable),
          ) as Spendable?;
          if (valueDes == null) continue;
          result.spendable.replace(valueDes);
          break;
        case r'spendableSetupPending':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.spendableSetupPending = valueDes;
          break;
        case r'totalCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.totalCents = valueDes;
          break;
        case r'transfersCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.transfersCents = valueDes;
          break;
        case r'upcomingInstallments':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(UpcomingInstallment)]),
          ) as BuiltList<UpcomingInstallment>;
          result.upcomingInstallments.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MonthlySummary deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MonthlySummaryBuilder();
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


