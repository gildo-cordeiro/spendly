// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monthly_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MonthlySummary extends MonthlySummary {
  @override
  final int? availableBalanceCents;
  @override
  final BudgetStatus? budget;
  @override
  final BuiltList<BudgetGroupShare> byBudgetGroup;
  @override
  final BuiltList<CategoryShare> byCategory;
  @override
  final BuiltList<RegistrantShare> byRegistrant;
  @override
  final int committedCents;
  @override
  final MonthEndForecast forecast;
  @override
  final int? incomeCents;
  @override
  final String month;
  @override
  final String nextMonth;
  @override
  final NextMonthInstallments nextMonthInstallments;
  @override
  final NextMonthRecurring nextMonthRecurring;
  @override
  final int paidCents;
  @override
  final int pendingCents;
  @override
  final String previousMonth;
  @override
  final Spendable? spendable;
  @override
  final bool spendableSetupPending;
  @override
  final int totalCents;
  @override
  final int transfersCents;
  @override
  final BuiltList<UpcomingInstallment> upcomingInstallments;

  factory _$MonthlySummary([void Function(MonthlySummaryBuilder)? updates]) =>
      (MonthlySummaryBuilder()..update(updates))._build();

  _$MonthlySummary._(
      {this.availableBalanceCents,
      this.budget,
      required this.byBudgetGroup,
      required this.byCategory,
      required this.byRegistrant,
      required this.committedCents,
      required this.forecast,
      this.incomeCents,
      required this.month,
      required this.nextMonth,
      required this.nextMonthInstallments,
      required this.nextMonthRecurring,
      required this.paidCents,
      required this.pendingCents,
      required this.previousMonth,
      this.spendable,
      required this.spendableSetupPending,
      required this.totalCents,
      required this.transfersCents,
      required this.upcomingInstallments})
      : super._();
  @override
  MonthlySummary rebuild(void Function(MonthlySummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MonthlySummaryBuilder toBuilder() => MonthlySummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MonthlySummary &&
        availableBalanceCents == other.availableBalanceCents &&
        budget == other.budget &&
        byBudgetGroup == other.byBudgetGroup &&
        byCategory == other.byCategory &&
        byRegistrant == other.byRegistrant &&
        committedCents == other.committedCents &&
        forecast == other.forecast &&
        incomeCents == other.incomeCents &&
        month == other.month &&
        nextMonth == other.nextMonth &&
        nextMonthInstallments == other.nextMonthInstallments &&
        nextMonthRecurring == other.nextMonthRecurring &&
        paidCents == other.paidCents &&
        pendingCents == other.pendingCents &&
        previousMonth == other.previousMonth &&
        spendable == other.spendable &&
        spendableSetupPending == other.spendableSetupPending &&
        totalCents == other.totalCents &&
        transfersCents == other.transfersCents &&
        upcomingInstallments == other.upcomingInstallments;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, availableBalanceCents.hashCode);
    _$hash = $jc(_$hash, budget.hashCode);
    _$hash = $jc(_$hash, byBudgetGroup.hashCode);
    _$hash = $jc(_$hash, byCategory.hashCode);
    _$hash = $jc(_$hash, byRegistrant.hashCode);
    _$hash = $jc(_$hash, committedCents.hashCode);
    _$hash = $jc(_$hash, forecast.hashCode);
    _$hash = $jc(_$hash, incomeCents.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, nextMonth.hashCode);
    _$hash = $jc(_$hash, nextMonthInstallments.hashCode);
    _$hash = $jc(_$hash, nextMonthRecurring.hashCode);
    _$hash = $jc(_$hash, paidCents.hashCode);
    _$hash = $jc(_$hash, pendingCents.hashCode);
    _$hash = $jc(_$hash, previousMonth.hashCode);
    _$hash = $jc(_$hash, spendable.hashCode);
    _$hash = $jc(_$hash, spendableSetupPending.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jc(_$hash, transfersCents.hashCode);
    _$hash = $jc(_$hash, upcomingInstallments.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MonthlySummary')
          ..add('availableBalanceCents', availableBalanceCents)
          ..add('budget', budget)
          ..add('byBudgetGroup', byBudgetGroup)
          ..add('byCategory', byCategory)
          ..add('byRegistrant', byRegistrant)
          ..add('committedCents', committedCents)
          ..add('forecast', forecast)
          ..add('incomeCents', incomeCents)
          ..add('month', month)
          ..add('nextMonth', nextMonth)
          ..add('nextMonthInstallments', nextMonthInstallments)
          ..add('nextMonthRecurring', nextMonthRecurring)
          ..add('paidCents', paidCents)
          ..add('pendingCents', pendingCents)
          ..add('previousMonth', previousMonth)
          ..add('spendable', spendable)
          ..add('spendableSetupPending', spendableSetupPending)
          ..add('totalCents', totalCents)
          ..add('transfersCents', transfersCents)
          ..add('upcomingInstallments', upcomingInstallments))
        .toString();
  }
}

class MonthlySummaryBuilder
    implements Builder<MonthlySummary, MonthlySummaryBuilder> {
  _$MonthlySummary? _$v;

  int? _availableBalanceCents;
  int? get availableBalanceCents => _$this._availableBalanceCents;
  set availableBalanceCents(int? availableBalanceCents) =>
      _$this._availableBalanceCents = availableBalanceCents;

  BudgetStatusBuilder? _budget;
  BudgetStatusBuilder get budget => _$this._budget ??= BudgetStatusBuilder();
  set budget(BudgetStatusBuilder? budget) => _$this._budget = budget;

  ListBuilder<BudgetGroupShare>? _byBudgetGroup;
  ListBuilder<BudgetGroupShare> get byBudgetGroup =>
      _$this._byBudgetGroup ??= ListBuilder<BudgetGroupShare>();
  set byBudgetGroup(ListBuilder<BudgetGroupShare>? byBudgetGroup) =>
      _$this._byBudgetGroup = byBudgetGroup;

  ListBuilder<CategoryShare>? _byCategory;
  ListBuilder<CategoryShare> get byCategory =>
      _$this._byCategory ??= ListBuilder<CategoryShare>();
  set byCategory(ListBuilder<CategoryShare>? byCategory) =>
      _$this._byCategory = byCategory;

  ListBuilder<RegistrantShare>? _byRegistrant;
  ListBuilder<RegistrantShare> get byRegistrant =>
      _$this._byRegistrant ??= ListBuilder<RegistrantShare>();
  set byRegistrant(ListBuilder<RegistrantShare>? byRegistrant) =>
      _$this._byRegistrant = byRegistrant;

  int? _committedCents;
  int? get committedCents => _$this._committedCents;
  set committedCents(int? committedCents) =>
      _$this._committedCents = committedCents;

  MonthEndForecastBuilder? _forecast;
  MonthEndForecastBuilder get forecast =>
      _$this._forecast ??= MonthEndForecastBuilder();
  set forecast(MonthEndForecastBuilder? forecast) =>
      _$this._forecast = forecast;

  int? _incomeCents;
  int? get incomeCents => _$this._incomeCents;
  set incomeCents(int? incomeCents) => _$this._incomeCents = incomeCents;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  String? _nextMonth;
  String? get nextMonth => _$this._nextMonth;
  set nextMonth(String? nextMonth) => _$this._nextMonth = nextMonth;

  NextMonthInstallmentsBuilder? _nextMonthInstallments;
  NextMonthInstallmentsBuilder get nextMonthInstallments =>
      _$this._nextMonthInstallments ??= NextMonthInstallmentsBuilder();
  set nextMonthInstallments(
          NextMonthInstallmentsBuilder? nextMonthInstallments) =>
      _$this._nextMonthInstallments = nextMonthInstallments;

  NextMonthRecurringBuilder? _nextMonthRecurring;
  NextMonthRecurringBuilder get nextMonthRecurring =>
      _$this._nextMonthRecurring ??= NextMonthRecurringBuilder();
  set nextMonthRecurring(NextMonthRecurringBuilder? nextMonthRecurring) =>
      _$this._nextMonthRecurring = nextMonthRecurring;

  int? _paidCents;
  int? get paidCents => _$this._paidCents;
  set paidCents(int? paidCents) => _$this._paidCents = paidCents;

  int? _pendingCents;
  int? get pendingCents => _$this._pendingCents;
  set pendingCents(int? pendingCents) => _$this._pendingCents = pendingCents;

  String? _previousMonth;
  String? get previousMonth => _$this._previousMonth;
  set previousMonth(String? previousMonth) =>
      _$this._previousMonth = previousMonth;

  SpendableBuilder? _spendable;
  SpendableBuilder get spendable => _$this._spendable ??= SpendableBuilder();
  set spendable(SpendableBuilder? spendable) => _$this._spendable = spendable;

  bool? _spendableSetupPending;
  bool? get spendableSetupPending => _$this._spendableSetupPending;
  set spendableSetupPending(bool? spendableSetupPending) =>
      _$this._spendableSetupPending = spendableSetupPending;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  int? _transfersCents;
  int? get transfersCents => _$this._transfersCents;
  set transfersCents(int? transfersCents) =>
      _$this._transfersCents = transfersCents;

  ListBuilder<UpcomingInstallment>? _upcomingInstallments;
  ListBuilder<UpcomingInstallment> get upcomingInstallments =>
      _$this._upcomingInstallments ??= ListBuilder<UpcomingInstallment>();
  set upcomingInstallments(
          ListBuilder<UpcomingInstallment>? upcomingInstallments) =>
      _$this._upcomingInstallments = upcomingInstallments;

  MonthlySummaryBuilder() {
    MonthlySummary._defaults(this);
  }

  MonthlySummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _availableBalanceCents = $v.availableBalanceCents;
      _budget = $v.budget?.toBuilder();
      _byBudgetGroup = $v.byBudgetGroup.toBuilder();
      _byCategory = $v.byCategory.toBuilder();
      _byRegistrant = $v.byRegistrant.toBuilder();
      _committedCents = $v.committedCents;
      _forecast = $v.forecast.toBuilder();
      _incomeCents = $v.incomeCents;
      _month = $v.month;
      _nextMonth = $v.nextMonth;
      _nextMonthInstallments = $v.nextMonthInstallments.toBuilder();
      _nextMonthRecurring = $v.nextMonthRecurring.toBuilder();
      _paidCents = $v.paidCents;
      _pendingCents = $v.pendingCents;
      _previousMonth = $v.previousMonth;
      _spendable = $v.spendable?.toBuilder();
      _spendableSetupPending = $v.spendableSetupPending;
      _totalCents = $v.totalCents;
      _transfersCents = $v.transfersCents;
      _upcomingInstallments = $v.upcomingInstallments.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MonthlySummary other) {
    _$v = other as _$MonthlySummary;
  }

  @override
  void update(void Function(MonthlySummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MonthlySummary build() => _build();

  _$MonthlySummary _build() {
    _$MonthlySummary _$result;
    try {
      _$result = _$v ??
          _$MonthlySummary._(
            availableBalanceCents: availableBalanceCents,
            budget: _budget?.build(),
            byBudgetGroup: byBudgetGroup.build(),
            byCategory: byCategory.build(),
            byRegistrant: byRegistrant.build(),
            committedCents: BuiltValueNullFieldError.checkNotNull(
                committedCents, r'MonthlySummary', 'committedCents'),
            forecast: forecast.build(),
            incomeCents: incomeCents,
            month: BuiltValueNullFieldError.checkNotNull(
                month, r'MonthlySummary', 'month'),
            nextMonth: BuiltValueNullFieldError.checkNotNull(
                nextMonth, r'MonthlySummary', 'nextMonth'),
            nextMonthInstallments: nextMonthInstallments.build(),
            nextMonthRecurring: nextMonthRecurring.build(),
            paidCents: BuiltValueNullFieldError.checkNotNull(
                paidCents, r'MonthlySummary', 'paidCents'),
            pendingCents: BuiltValueNullFieldError.checkNotNull(
                pendingCents, r'MonthlySummary', 'pendingCents'),
            previousMonth: BuiltValueNullFieldError.checkNotNull(
                previousMonth, r'MonthlySummary', 'previousMonth'),
            spendable: _spendable?.build(),
            spendableSetupPending: BuiltValueNullFieldError.checkNotNull(
                spendableSetupPending,
                r'MonthlySummary',
                'spendableSetupPending'),
            totalCents: BuiltValueNullFieldError.checkNotNull(
                totalCents, r'MonthlySummary', 'totalCents'),
            transfersCents: BuiltValueNullFieldError.checkNotNull(
                transfersCents, r'MonthlySummary', 'transfersCents'),
            upcomingInstallments: upcomingInstallments.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'budget';
        _budget?.build();
        _$failedField = 'byBudgetGroup';
        byBudgetGroup.build();
        _$failedField = 'byCategory';
        byCategory.build();
        _$failedField = 'byRegistrant';
        byRegistrant.build();

        _$failedField = 'forecast';
        forecast.build();

        _$failedField = 'nextMonthInstallments';
        nextMonthInstallments.build();
        _$failedField = 'nextMonthRecurring';
        nextMonthRecurring.build();

        _$failedField = 'spendable';
        _spendable?.build();

        _$failedField = 'upcomingInstallments';
        upcomingInstallments.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MonthlySummary', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
