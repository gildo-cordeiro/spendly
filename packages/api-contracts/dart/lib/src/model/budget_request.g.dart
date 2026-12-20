// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BudgetRequest extends BudgetRequest {
  @override
  final int amountCents;

  factory _$BudgetRequest([void Function(BudgetRequestBuilder)? updates]) =>
      (BudgetRequestBuilder()..update(updates))._build();

  _$BudgetRequest._({required this.amountCents}) : super._();
  @override
  BudgetRequest rebuild(void Function(BudgetRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BudgetRequestBuilder toBuilder() => BudgetRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BudgetRequest && amountCents == other.amountCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BudgetRequest')
          ..add('amountCents', amountCents))
        .toString();
  }
}

class BudgetRequestBuilder
    implements Builder<BudgetRequest, BudgetRequestBuilder> {
  _$BudgetRequest? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  BudgetRequestBuilder() {
    BudgetRequest._defaults(this);
  }

  BudgetRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BudgetRequest other) {
    _$v = other as _$BudgetRequest;
  }

  @override
  void update(void Function(BudgetRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BudgetRequest build() => _build();

  _$BudgetRequest _build() {
    final _$result = _$v ??
        _$BudgetRequest._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'BudgetRequest', 'amountCents'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
