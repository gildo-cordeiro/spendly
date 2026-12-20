// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BudgetStatus extends BudgetStatus {
  @override
  final int amountCents;
  @override
  final int balanceCents;
  @override
  final int usedBasisPoints;

  factory _$BudgetStatus([void Function(BudgetStatusBuilder)? updates]) =>
      (BudgetStatusBuilder()..update(updates))._build();

  _$BudgetStatus._(
      {required this.amountCents,
      required this.balanceCents,
      required this.usedBasisPoints})
      : super._();
  @override
  BudgetStatus rebuild(void Function(BudgetStatusBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BudgetStatusBuilder toBuilder() => BudgetStatusBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BudgetStatus &&
        amountCents == other.amountCents &&
        balanceCents == other.balanceCents &&
        usedBasisPoints == other.usedBasisPoints;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, balanceCents.hashCode);
    _$hash = $jc(_$hash, usedBasisPoints.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BudgetStatus')
          ..add('amountCents', amountCents)
          ..add('balanceCents', balanceCents)
          ..add('usedBasisPoints', usedBasisPoints))
        .toString();
  }
}

class BudgetStatusBuilder
    implements Builder<BudgetStatus, BudgetStatusBuilder> {
  _$BudgetStatus? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  int? _balanceCents;
  int? get balanceCents => _$this._balanceCents;
  set balanceCents(int? balanceCents) => _$this._balanceCents = balanceCents;

  int? _usedBasisPoints;
  int? get usedBasisPoints => _$this._usedBasisPoints;
  set usedBasisPoints(int? usedBasisPoints) =>
      _$this._usedBasisPoints = usedBasisPoints;

  BudgetStatusBuilder() {
    BudgetStatus._defaults(this);
  }

  BudgetStatusBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _balanceCents = $v.balanceCents;
      _usedBasisPoints = $v.usedBasisPoints;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BudgetStatus other) {
    _$v = other as _$BudgetStatus;
  }

  @override
  void update(void Function(BudgetStatusBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BudgetStatus build() => _build();

  _$BudgetStatus _build() {
    final _$result = _$v ??
        _$BudgetStatus._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'BudgetStatus', 'amountCents'),
          balanceCents: BuiltValueNullFieldError.checkNotNull(
              balanceCents, r'BudgetStatus', 'balanceCents'),
          usedBasisPoints: BuiltValueNullFieldError.checkNotNull(
              usedBasisPoints, r'BudgetStatus', 'usedBasisPoints'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
