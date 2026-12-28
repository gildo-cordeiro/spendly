// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'spendable.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Spendable extends Spendable {
  @override
  final int accountBalanceCents;
  @override
  final int payableCents;
  @override
  final BuiltList<Payable> payables;
  @override
  final BuiltList<PendingIncome> pendingReceipts;
  @override
  final int savingsMissingCents;
  @override
  final int spendableCents;
  @override
  final Date until;

  factory _$Spendable([void Function(SpendableBuilder)? updates]) =>
      (SpendableBuilder()..update(updates))._build();

  _$Spendable._(
      {required this.accountBalanceCents,
      required this.payableCents,
      required this.payables,
      required this.pendingReceipts,
      required this.savingsMissingCents,
      required this.spendableCents,
      required this.until})
      : super._();
  @override
  Spendable rebuild(void Function(SpendableBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SpendableBuilder toBuilder() => SpendableBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Spendable &&
        accountBalanceCents == other.accountBalanceCents &&
        payableCents == other.payableCents &&
        payables == other.payables &&
        pendingReceipts == other.pendingReceipts &&
        savingsMissingCents == other.savingsMissingCents &&
        spendableCents == other.spendableCents &&
        until == other.until;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountBalanceCents.hashCode);
    _$hash = $jc(_$hash, payableCents.hashCode);
    _$hash = $jc(_$hash, payables.hashCode);
    _$hash = $jc(_$hash, pendingReceipts.hashCode);
    _$hash = $jc(_$hash, savingsMissingCents.hashCode);
    _$hash = $jc(_$hash, spendableCents.hashCode);
    _$hash = $jc(_$hash, until.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Spendable')
          ..add('accountBalanceCents', accountBalanceCents)
          ..add('payableCents', payableCents)
          ..add('payables', payables)
          ..add('pendingReceipts', pendingReceipts)
          ..add('savingsMissingCents', savingsMissingCents)
          ..add('spendableCents', spendableCents)
          ..add('until', until))
        .toString();
  }
}

class SpendableBuilder implements Builder<Spendable, SpendableBuilder> {
  _$Spendable? _$v;

  int? _accountBalanceCents;
  int? get accountBalanceCents => _$this._accountBalanceCents;
  set accountBalanceCents(int? accountBalanceCents) =>
      _$this._accountBalanceCents = accountBalanceCents;

  int? _payableCents;
  int? get payableCents => _$this._payableCents;
  set payableCents(int? payableCents) => _$this._payableCents = payableCents;

  ListBuilder<Payable>? _payables;
  ListBuilder<Payable> get payables =>
      _$this._payables ??= ListBuilder<Payable>();
  set payables(ListBuilder<Payable>? payables) => _$this._payables = payables;

  ListBuilder<PendingIncome>? _pendingReceipts;
  ListBuilder<PendingIncome> get pendingReceipts =>
      _$this._pendingReceipts ??= ListBuilder<PendingIncome>();
  set pendingReceipts(ListBuilder<PendingIncome>? pendingReceipts) =>
      _$this._pendingReceipts = pendingReceipts;

  int? _savingsMissingCents;
  int? get savingsMissingCents => _$this._savingsMissingCents;
  set savingsMissingCents(int? savingsMissingCents) =>
      _$this._savingsMissingCents = savingsMissingCents;

  int? _spendableCents;
  int? get spendableCents => _$this._spendableCents;
  set spendableCents(int? spendableCents) =>
      _$this._spendableCents = spendableCents;

  Date? _until;
  Date? get until => _$this._until;
  set until(Date? until) => _$this._until = until;

  SpendableBuilder() {
    Spendable._defaults(this);
  }

  SpendableBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountBalanceCents = $v.accountBalanceCents;
      _payableCents = $v.payableCents;
      _payables = $v.payables.toBuilder();
      _pendingReceipts = $v.pendingReceipts.toBuilder();
      _savingsMissingCents = $v.savingsMissingCents;
      _spendableCents = $v.spendableCents;
      _until = $v.until;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Spendable other) {
    _$v = other as _$Spendable;
  }

  @override
  void update(void Function(SpendableBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Spendable build() => _build();

  _$Spendable _build() {
    _$Spendable _$result;
    try {
      _$result = _$v ??
          _$Spendable._(
            accountBalanceCents: BuiltValueNullFieldError.checkNotNull(
                accountBalanceCents, r'Spendable', 'accountBalanceCents'),
            payableCents: BuiltValueNullFieldError.checkNotNull(
                payableCents, r'Spendable', 'payableCents'),
            payables: payables.build(),
            pendingReceipts: pendingReceipts.build(),
            savingsMissingCents: BuiltValueNullFieldError.checkNotNull(
                savingsMissingCents, r'Spendable', 'savingsMissingCents'),
            spendableCents: BuiltValueNullFieldError.checkNotNull(
                spendableCents, r'Spendable', 'spendableCents'),
            until: BuiltValueNullFieldError.checkNotNull(
                until, r'Spendable', 'until'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'payables';
        payables.build();
        _$failedField = 'pendingReceipts';
        pendingReceipts.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Spendable', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
