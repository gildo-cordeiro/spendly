// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forecast_day_total.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ForecastDayTotal extends ForecastDayTotal {
  @override
  final Date date;
  @override
  final int totalCents;

  factory _$ForecastDayTotal(
          [void Function(ForecastDayTotalBuilder)? updates]) =>
      (ForecastDayTotalBuilder()..update(updates))._build();

  _$ForecastDayTotal._({required this.date, required this.totalCents})
      : super._();
  @override
  ForecastDayTotal rebuild(void Function(ForecastDayTotalBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ForecastDayTotalBuilder toBuilder() =>
      ForecastDayTotalBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ForecastDayTotal &&
        date == other.date &&
        totalCents == other.totalCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ForecastDayTotal')
          ..add('date', date)
          ..add('totalCents', totalCents))
        .toString();
  }
}

class ForecastDayTotalBuilder
    implements Builder<ForecastDayTotal, ForecastDayTotalBuilder> {
  _$ForecastDayTotal? _$v;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  ForecastDayTotalBuilder() {
    ForecastDayTotal._defaults(this);
  }

  ForecastDayTotalBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _date = $v.date;
      _totalCents = $v.totalCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ForecastDayTotal other) {
    _$v = other as _$ForecastDayTotal;
  }

  @override
  void update(void Function(ForecastDayTotalBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ForecastDayTotal build() => _build();

  _$ForecastDayTotal _build() {
    final _$result = _$v ??
        _$ForecastDayTotal._(
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'ForecastDayTotal', 'date'),
          totalCents: BuiltValueNullFieldError.checkNotNull(
              totalCents, r'ForecastDayTotal', 'totalCents'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
