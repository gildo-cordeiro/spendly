// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'month_end_forecast.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MonthEndForecast extends MonthEndForecast {
  @override
  final int balanceCents;
  @override
  final int incomeCents;
  @override
  final int spentCents;
  @override
  final BuiltList<ForecastItem> upcoming;
  @override
  final int upcomingFixedCents;
  @override
  final int upcomingInstallmentsCents;

  factory _$MonthEndForecast(
          [void Function(MonthEndForecastBuilder)? updates]) =>
      (MonthEndForecastBuilder()..update(updates))._build();

  _$MonthEndForecast._(
      {required this.balanceCents,
      required this.incomeCents,
      required this.spentCents,
      required this.upcoming,
      required this.upcomingFixedCents,
      required this.upcomingInstallmentsCents})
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
        incomeCents == other.incomeCents &&
        spentCents == other.spentCents &&
        upcoming == other.upcoming &&
        upcomingFixedCents == other.upcomingFixedCents &&
        upcomingInstallmentsCents == other.upcomingInstallmentsCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, balanceCents.hashCode);
    _$hash = $jc(_$hash, incomeCents.hashCode);
    _$hash = $jc(_$hash, spentCents.hashCode);
    _$hash = $jc(_$hash, upcoming.hashCode);
    _$hash = $jc(_$hash, upcomingFixedCents.hashCode);
    _$hash = $jc(_$hash, upcomingInstallmentsCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MonthEndForecast')
          ..add('balanceCents', balanceCents)
          ..add('incomeCents', incomeCents)
          ..add('spentCents', spentCents)
          ..add('upcoming', upcoming)
          ..add('upcomingFixedCents', upcomingFixedCents)
          ..add('upcomingInstallmentsCents', upcomingInstallmentsCents))
        .toString();
  }
}

class MonthEndForecastBuilder
    implements Builder<MonthEndForecast, MonthEndForecastBuilder> {
  _$MonthEndForecast? _$v;

  int? _balanceCents;
  int? get balanceCents => _$this._balanceCents;
  set balanceCents(int? balanceCents) => _$this._balanceCents = balanceCents;

  int? _incomeCents;
  int? get incomeCents => _$this._incomeCents;
  set incomeCents(int? incomeCents) => _$this._incomeCents = incomeCents;

  int? _spentCents;
  int? get spentCents => _$this._spentCents;
  set spentCents(int? spentCents) => _$this._spentCents = spentCents;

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

  MonthEndForecastBuilder() {
    MonthEndForecast._defaults(this);
  }

  MonthEndForecastBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _balanceCents = $v.balanceCents;
      _incomeCents = $v.incomeCents;
      _spentCents = $v.spentCents;
      _upcoming = $v.upcoming.toBuilder();
      _upcomingFixedCents = $v.upcomingFixedCents;
      _upcomingInstallmentsCents = $v.upcomingInstallmentsCents;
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
            incomeCents: BuiltValueNullFieldError.checkNotNull(
                incomeCents, r'MonthEndForecast', 'incomeCents'),
            spentCents: BuiltValueNullFieldError.checkNotNull(
                spentCents, r'MonthEndForecast', 'spentCents'),
            upcoming: upcoming.build(),
            upcomingFixedCents: BuiltValueNullFieldError.checkNotNull(
                upcomingFixedCents, r'MonthEndForecast', 'upcomingFixedCents'),
            upcomingInstallmentsCents: BuiltValueNullFieldError.checkNotNull(
                upcomingInstallmentsCents,
                r'MonthEndForecast',
                'upcomingInstallmentsCents'),
          );
    } catch (_) {
      late String _$failedField;
      try {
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
