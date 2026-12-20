// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'next_month_installments.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NextMonthInstallments extends NextMonthInstallments {
  @override
  final BuiltList<InstallmentPurchase> purchases;
  @override
  final int totalCents;

  factory _$NextMonthInstallments(
          [void Function(NextMonthInstallmentsBuilder)? updates]) =>
      (NextMonthInstallmentsBuilder()..update(updates))._build();

  _$NextMonthInstallments._({required this.purchases, required this.totalCents})
      : super._();
  @override
  NextMonthInstallments rebuild(
          void Function(NextMonthInstallmentsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NextMonthInstallmentsBuilder toBuilder() =>
      NextMonthInstallmentsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NextMonthInstallments &&
        purchases == other.purchases &&
        totalCents == other.totalCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, purchases.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NextMonthInstallments')
          ..add('purchases', purchases)
          ..add('totalCents', totalCents))
        .toString();
  }
}

class NextMonthInstallmentsBuilder
    implements Builder<NextMonthInstallments, NextMonthInstallmentsBuilder> {
  _$NextMonthInstallments? _$v;

  ListBuilder<InstallmentPurchase>? _purchases;
  ListBuilder<InstallmentPurchase> get purchases =>
      _$this._purchases ??= ListBuilder<InstallmentPurchase>();
  set purchases(ListBuilder<InstallmentPurchase>? purchases) =>
      _$this._purchases = purchases;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  NextMonthInstallmentsBuilder() {
    NextMonthInstallments._defaults(this);
  }

  NextMonthInstallmentsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _purchases = $v.purchases.toBuilder();
      _totalCents = $v.totalCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NextMonthInstallments other) {
    _$v = other as _$NextMonthInstallments;
  }

  @override
  void update(void Function(NextMonthInstallmentsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NextMonthInstallments build() => _build();

  _$NextMonthInstallments _build() {
    _$NextMonthInstallments _$result;
    try {
      _$result = _$v ??
          _$NextMonthInstallments._(
            purchases: purchases.build(),
            totalCents: BuiltValueNullFieldError.checkNotNull(
                totalCents, r'NextMonthInstallments', 'totalCents'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'purchases';
        purchases.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'NextMonthInstallments', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
