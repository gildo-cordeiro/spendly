// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_balance.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AccountBalance extends AccountBalance {
  @override
  final bool configured;
  @override
  final BuiltList<PendingIncome> futureIncomes;

  factory _$AccountBalance([void Function(AccountBalanceBuilder)? updates]) =>
      (AccountBalanceBuilder()..update(updates))._build();

  _$AccountBalance._({required this.configured, required this.futureIncomes})
      : super._();
  @override
  AccountBalance rebuild(void Function(AccountBalanceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AccountBalanceBuilder toBuilder() => AccountBalanceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AccountBalance &&
        configured == other.configured &&
        futureIncomes == other.futureIncomes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, configured.hashCode);
    _$hash = $jc(_$hash, futureIncomes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AccountBalance')
          ..add('configured', configured)
          ..add('futureIncomes', futureIncomes))
        .toString();
  }
}

class AccountBalanceBuilder
    implements Builder<AccountBalance, AccountBalanceBuilder> {
  _$AccountBalance? _$v;

  bool? _configured;
  bool? get configured => _$this._configured;
  set configured(bool? configured) => _$this._configured = configured;

  ListBuilder<PendingIncome>? _futureIncomes;
  ListBuilder<PendingIncome> get futureIncomes =>
      _$this._futureIncomes ??= ListBuilder<PendingIncome>();
  set futureIncomes(ListBuilder<PendingIncome>? futureIncomes) =>
      _$this._futureIncomes = futureIncomes;

  AccountBalanceBuilder() {
    AccountBalance._defaults(this);
  }

  AccountBalanceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _configured = $v.configured;
      _futureIncomes = $v.futureIncomes.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AccountBalance other) {
    _$v = other as _$AccountBalance;
  }

  @override
  void update(void Function(AccountBalanceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AccountBalance build() => _build();

  _$AccountBalance _build() {
    _$AccountBalance _$result;
    try {
      _$result = _$v ??
          _$AccountBalance._(
            configured: BuiltValueNullFieldError.checkNotNull(
                configured, r'AccountBalance', 'configured'),
            futureIncomes: futureIncomes.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'futureIncomes';
        futureIncomes.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AccountBalance', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
