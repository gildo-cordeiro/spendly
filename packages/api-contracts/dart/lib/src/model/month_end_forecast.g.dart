// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'month_end_forecast.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MonthEndForecast extends MonthEndForecast {
  @override
  final int balanceCents;
  @override
  final BuiltList<ForecastDayTotal> dailyTotals;
  @override
  final int incomeCents;
  @override
  final int overdueCents;
  @override
  final BuiltList<ForecastPeriod> periods;
  @override
  final ForecastShares shares;
  @override
  final int spentCents;
  @override
  final int transfersCents;
  @override
  final BuiltList<ForecastItem> upcoming;
  @override
  final int upcomingFixedCents;
  @override
  final int upcomingInstallmentsCents;
  @override
  final int upcomingTotalCents;

  factory _$MonthEndForecast(
          [void Function(MonthEndForecastBuilder)? updates]) =>
      (MonthEndForecastBuilder()..update(updates))._build();

  _$MonthEndForecast._(
      {required this.balanceCents,
      required this.dailyTotals,
      required this.incomeCents,
      required this.overdueCents,
      required this.periods,
      required this.shares,
      required this.spentCents,
      required this.transfersCents,
      required this.upcoming,
      required this.upcomingFixedCents,
      required this.upcomingInstallmentsCents,
      required this.upcomingTotalCents})
      : super._();
  @override
  MonthEndForecast rebuild(void Function(MonthEndForecastBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MonthEndForecastBuilder toBuilder() =>
      MonthEndForecastBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MonthEndForecast &&
        balanceCents == other.balanceCents &&
        dailyTotals == other.dailyTotals &&
        incomeCents == other.incomeCents &&
        overdueCents == other.overdueCents &&
        periods == other.periods &&
        shares == other.shares &&
        spentCents == other.spentCents &&
        transfersCents == other.transfersCents &&
        upcoming == other.upcoming &&
        upcomingFixedCents == other.upcomingFixedCents &&
        upcomingInstallmentsCents == other.upcomingInstallmentsCents &&
        upcomingTotalCents == other.upcomingTotalCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, balanceCents.hashCode);
    _$hash = $jc(_$hash, dailyTotals.hashCode);
    _$hash = $jc(_$hash, incomeCents.hashCode);
    _$hash = $jc(_$hash, overdueCents.hashCode);
    _$hash = $jc(_$hash, periods.hashCode);
    _$hash = $jc(_$hash, shares.hashCode);
    _$hash = $jc(_$hash, spentCents.hashCode);
    _$hash = $jc(_$hash, transfersCents.hashCode);
    _$hash = $jc(_$hash, upcoming.hashCode);
    _$hash = $jc(_$hash, upcomingFixedCents.hashCode);
    _$hash = $jc(_$hash, upcomingInstallmentsCents.hashCode);
    _$hash = $jc(_$hash, upcomingTotalCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MonthEndForecast')
          ..add('balanceCents', balanceCents)
          ..add('dailyTotals', dailyTotals)
          ..add('incomeCents', incomeCents)
          ..add('overdueCents', overdueCents)
          ..add('periods', periods)
          ..add('shares', shares)
          ..add('spentCents', spentCents)
          ..add('transfersCents', transfersCents)
          ..add('upcoming', upcoming)
          ..add('upcomingFixedCents', upcomingFixedCents)
          ..add('upcomingInstallmentsCents', upcomingInstallmentsCents)
          ..add('upcomingTotalCents', upcomingTotalCents))
        .toString();
  }
}

class MonthEndForecastBuilder
    implements Builder<MonthEndForecast, MonthEndForecastBuilder> {
  _$MonthEndForecast? _$v;

  int? _balanceCents;
  int? get balanceCents => _$this._balanceCents;
  set balanceCents(int? balanceCents) => _$this._balanceCents = balanceCents;

  ListBuilder<ForecastDayTotal>? _dailyTotals;
  ListBuilder<ForecastDayTotal> get dailyTotals =>
      _$this._dailyTotals ??= ListBuilder<ForecastDayTotal>();
  set dailyTotals(ListBuilder<ForecastDayTotal>? dailyTotals) =>
      _$this._dailyTotals = dailyTotals;

  int? _incomeCents;
  int? get incomeCents => _$this._incomeCents;
  set incomeCents(int? incomeCents) => _$this._incomeCents = incomeCents;

  int? _overdueCents;
  int? get overdueCents => _$this._overdueCents;
  set overdueCents(int? overdueCents) => _$this._overdueCents = overdueCents;

  ListBuilder<ForecastPeriod>? _periods;
  ListBuilder<ForecastPeriod> get periods =>
      _$this._periods ??= ListBuilder<ForecastPeriod>();
  set periods(ListBuilder<ForecastPeriod>? periods) =>
      _$this._periods = periods;

  ForecastSharesBuilder? _shares;
  ForecastSharesBuilder get shares =>
      _$this._shares ??= ForecastSharesBuilder();
  set shares(ForecastSharesBuilder? shares) => _$this._shares = shares;

  int? _spentCents;
  int? get spentCents => _$this._spentCents;
  set spentCents(int? spentCents) => _$this._spentCents = spentCents;

  int? _transfersCents;
  int? get transfersCents => _$this._transfersCents;
  set transfersCents(int? transfersCents) =>
      _$this._transfersCents = transfersCents;

  ListBuilder<ForecastItem>? _upcoming;
  ListBuilder<ForecastItem> get upcoming =>
      _$this._upcoming ??= ListBuilder<ForecastItem>();
  set upcoming(ListBuilder<ForecastItem>? upcoming) =>
      _$this._upcoming = upcoming;

  int? _upcomingFixedCents;
  int? get upcomingFixedCents => _$this._upcomingFixedCents;
  set upcomingFixedCents(int? upcomingFixedCents) =>
      _$this._upcomingFixedCents = upcomingFixedCents;

  int? _upcomingInstallmentsCents;
  int? get upcomingInstallmentsCents => _$this._upcomingInstallmentsCents;
  set upcomingInstallmentsCents(int? upcomingInstallmentsCents) =>
      _$this._upcomingInstallmentsCents = upcomingInstallmentsCents;

  int? _upcomingTotalCents;
  int? get upcomingTotalCents => _$this._upcomingTotalCents;
  set upcomingTotalCents(int? upcomingTotalCents) =>
      _$this._upcomingTotalCents = upcomingTotalCents;

  MonthEndForecastBuilder() {
    MonthEndForecast._defaults(this);
  }

  MonthEndForecastBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _balanceCents = $v.balanceCents;
      _dailyTotals = $v.dailyTotals.toBuilder();
      _incomeCents = $v.incomeCents;
      _overdueCents = $v.overdueCents;
      _periods = $v.periods.toBuilder();
      _shares = $v.shares.toBuilder();
      _spentCents = $v.spentCents;
      _transfersCents = $v.transfersCents;
      _upcoming = $v.upcoming.toBuilder();
      _upcomingFixedCents = $v.upcomingFixedCents;
      _upcomingInstallmentsCents = $v.upcomingInstallmentsCents;
      _upcomingTotalCents = $v.upcomingTotalCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MonthEndForecast other) {
    _$v = other as _$MonthEndForecast;
  }

  @override
  void update(void Function(MonthEndForecastBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MonthEndForecast build() => _build();

  _$MonthEndForecast _build() {
    _$MonthEndForecast _$result;
    try {
      _$result = _$v ??
          _$MonthEndForecast._(
            balanceCents: BuiltValueNullFieldError.checkNotNull(
                balanceCents, r'MonthEndForecast', 'balanceCents'),
            dailyTotals: dailyTotals.build(),
            incomeCents: BuiltValueNullFieldError.checkNotNull(
                incomeCents, r'MonthEndForecast', 'incomeCents'),
            overdueCents: BuiltValueNullFieldError.checkNotNull(
                overdueCents, r'MonthEndForecast', 'overdueCents'),
            periods: periods.build(),
            shares: shares.build(),
            spentCents: BuiltValueNullFieldError.checkNotNull(
                spentCents, r'MonthEndForecast', 'spentCents'),
            transfersCents: BuiltValueNullFieldError.checkNotNull(
                transfersCents, r'MonthEndForecast', 'transfersCents'),
            upcoming: upcoming.build(),
            upcomingFixedCents: BuiltValueNullFieldError.checkNotNull(
                upcomingFixedCents, r'MonthEndForecast', 'upcomingFixedCents'),
            upcomingInstallmentsCents: BuiltValueNullFieldError.checkNotNull(
                upcomingInstallmentsCents,
                r'MonthEndForecast',
                'upcomingInstallmentsCents'),
            upcomingTotalCents: BuiltValueNullFieldError.checkNotNull(
                upcomingTotalCents, r'MonthEndForecast', 'upcomingTotalCents'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'dailyTotals';
        dailyTotals.build();

        _$failedField = 'periods';
        periods.build();
        _$failedField = 'shares';
        shares.build();

        _$failedField = 'upcoming';
        upcoming.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MonthEndForecast', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
