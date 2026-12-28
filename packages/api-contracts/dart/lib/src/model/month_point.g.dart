// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'month_point.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MonthPoint extends MonthPoint {
  @override
  final int? balanceCents;
  @override
  final int expensesCents;
  @override
  final int goalTransfersCents;
  @override
  final int? incomeCents;
  @override
  final String month;
  @override
  final int paidCents;

  factory _$MonthPoint([void Function(MonthPointBuilder)? updates]) =>
      (MonthPointBuilder()..update(updates))._build();

  _$MonthPoint._(
      {this.balanceCents,
      required this.expensesCents,
      required this.goalTransfersCents,
      this.incomeCents,
      required this.month,
      required this.paidCents})
      : super._();
  @override
  MonthPoint rebuild(void Function(MonthPointBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MonthPointBuilder toBuilder() => MonthPointBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MonthPoint &&
        balanceCents == other.balanceCents &&
        expensesCents == other.expensesCents &&
        goalTransfersCents == other.goalTransfersCents &&
        incomeCents == other.incomeCents &&
        month == other.month &&
        paidCents == other.paidCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, balanceCents.hashCode);
    _$hash = $jc(_$hash, expensesCents.hashCode);
    _$hash = $jc(_$hash, goalTransfersCents.hashCode);
    _$hash = $jc(_$hash, incomeCents.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, paidCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MonthPoint')
          ..add('balanceCents', balanceCents)
          ..add('expensesCents', expensesCents)
          ..add('goalTransfersCents', goalTransfersCents)
          ..add('incomeCents', incomeCents)
          ..add('month', month)
          ..add('paidCents', paidCents))
        .toString();
  }
}

class MonthPointBuilder implements Builder<MonthPoint, MonthPointBuilder> {
  _$MonthPoint? _$v;

  int? _balanceCents;
  int? get balanceCents => _$this._balanceCents;
  set balanceCents(int? balanceCents) => _$this._balanceCents = balanceCents;

  int? _expensesCents;
  int? get expensesCents => _$this._expensesCents;
  set expensesCents(int? expensesCents) =>
      _$this._expensesCents = expensesCents;

  int? _goalTransfersCents;
  int? get goalTransfersCents => _$this._goalTransfersCents;
  set goalTransfersCents(int? goalTransfersCents) =>
      _$this._goalTransfersCents = goalTransfersCents;

  int? _incomeCents;
  int? get incomeCents => _$this._incomeCents;
  set incomeCents(int? incomeCents) => _$this._incomeCents = incomeCents;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  int? _paidCents;
  int? get paidCents => _$this._paidCents;
  set paidCents(int? paidCents) => _$this._paidCents = paidCents;

  MonthPointBuilder() {
    MonthPoint._defaults(this);
  }

  MonthPointBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _balanceCents = $v.balanceCents;
      _expensesCents = $v.expensesCents;
      _goalTransfersCents = $v.goalTransfersCents;
      _incomeCents = $v.incomeCents;
      _month = $v.month;
      _paidCents = $v.paidCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MonthPoint other) {
    _$v = other as _$MonthPoint;
  }

  @override
  void update(void Function(MonthPointBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MonthPoint build() => _build();

  _$MonthPoint _build() {
    final _$result = _$v ??
        _$MonthPoint._(
          balanceCents: balanceCents,
          expensesCents: BuiltValueNullFieldError.checkNotNull(
              expensesCents, r'MonthPoint', 'expensesCents'),
          goalTransfersCents: BuiltValueNullFieldError.checkNotNull(
              goalTransfersCents, r'MonthPoint', 'goalTransfersCents'),
          incomeCents: incomeCents,
          month: BuiltValueNullFieldError.checkNotNull(
              month, r'MonthPoint', 'month'),
          paidCents: BuiltValueNullFieldError.checkNotNull(
              paidCents, r'MonthPoint', 'paidCents'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
