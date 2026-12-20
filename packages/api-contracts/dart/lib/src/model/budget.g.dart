// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Budget extends Budget {
  @override
  final int amountCents;
  @override
  final String month;

  factory _$Budget([void Function(BudgetBuilder)? updates]) =>
      (BudgetBuilder()..update(updates))._build();

  _$Budget._({required this.amountCents, required this.month}) : super._();
  @override
  Budget rebuild(void Function(BudgetBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BudgetBuilder toBuilder() => BudgetBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Budget &&
        amountCents == other.amountCents &&
        month == other.month;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Budget')
          ..add('amountCents', amountCents)
          ..add('month', month))
        .toString();
  }
}

class BudgetBuilder implements Builder<Budget, BudgetBuilder> {
  _$Budget? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  BudgetBuilder() {
    Budget._defaults(this);
  }

  BudgetBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _month = $v.month;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Budget other) {
    _$v = other as _$Budget;
  }

  @override
  void update(void Function(BudgetBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Budget build() => _build();

  _$Budget _build() {
    final _$result = _$v ??
        _$Budget._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'Budget', 'amountCents'),
          month:
              BuiltValueNullFieldError.checkNotNull(month, r'Budget', 'month'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
