// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_account_balance_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StartAccountBalanceRequest extends StartAccountBalanceRequest {
  @override
  final int balanceCents;
  @override
  final BuiltSet<String> receivedIncomeIds;

  factory _$StartAccountBalanceRequest(
          [void Function(StartAccountBalanceRequestBuilder)? updates]) =>
      (StartAccountBalanceRequestBuilder()..update(updates))._build();

  _$StartAccountBalanceRequest._(
      {required this.balanceCents, required this.receivedIncomeIds})
      : super._();
  @override
  StartAccountBalanceRequest rebuild(
          void Function(StartAccountBalanceRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StartAccountBalanceRequestBuilder toBuilder() =>
      StartAccountBalanceRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StartAccountBalanceRequest &&
        balanceCents == other.balanceCents &&
        receivedIncomeIds == other.receivedIncomeIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, balanceCents.hashCode);
    _$hash = $jc(_$hash, receivedIncomeIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StartAccountBalanceRequest')
          ..add('balanceCents', balanceCents)
          ..add('receivedIncomeIds', receivedIncomeIds))
        .toString();
  }
}

class StartAccountBalanceRequestBuilder
    implements
        Builder<StartAccountBalanceRequest, StartAccountBalanceRequestBuilder> {
  _$StartAccountBalanceRequest? _$v;

  int? _balanceCents;
  int? get balanceCents => _$this._balanceCents;
  set balanceCents(int? balanceCents) => _$this._balanceCents = balanceCents;

  SetBuilder<String>? _receivedIncomeIds;
  SetBuilder<String> get receivedIncomeIds =>
      _$this._receivedIncomeIds ??= SetBuilder<String>();
  set receivedIncomeIds(SetBuilder<String>? receivedIncomeIds) =>
      _$this._receivedIncomeIds = receivedIncomeIds;

  StartAccountBalanceRequestBuilder() {
    StartAccountBalanceRequest._defaults(this);
  }

  StartAccountBalanceRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _balanceCents = $v.balanceCents;
      _receivedIncomeIds = $v.receivedIncomeIds.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StartAccountBalanceRequest other) {
    _$v = other as _$StartAccountBalanceRequest;
  }

  @override
  void update(void Function(StartAccountBalanceRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StartAccountBalanceRequest build() => _build();

  _$StartAccountBalanceRequest _build() {
    _$StartAccountBalanceRequest _$result;
    try {
      _$result = _$v ??
          _$StartAccountBalanceRequest._(
            balanceCents: BuiltValueNullFieldError.checkNotNull(
                balanceCents, r'StartAccountBalanceRequest', 'balanceCents'),
            receivedIncomeIds: receivedIncomeIds.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'receivedIncomeIds';
        receivedIncomeIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'StartAccountBalanceRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
