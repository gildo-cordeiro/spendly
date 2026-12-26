// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'yield_adjustment_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$YieldAdjustmentRequest extends YieldAdjustmentRequest {
  @override
  final int balanceCents;
  @override
  final Date date;

  factory _$YieldAdjustmentRequest(
          [void Function(YieldAdjustmentRequestBuilder)? updates]) =>
      (YieldAdjustmentRequestBuilder()..update(updates))._build();

  _$YieldAdjustmentRequest._({required this.balanceCents, required this.date})
      : super._();
  @override
  YieldAdjustmentRequest rebuild(
          void Function(YieldAdjustmentRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  YieldAdjustmentRequestBuilder toBuilder() =>
      YieldAdjustmentRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is YieldAdjustmentRequest &&
        balanceCents == other.balanceCents &&
        date == other.date;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, balanceCents.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'YieldAdjustmentRequest')
          ..add('balanceCents', balanceCents)
          ..add('date', date))
        .toString();
  }
}

class YieldAdjustmentRequestBuilder
    implements Builder<YieldAdjustmentRequest, YieldAdjustmentRequestBuilder> {
  _$YieldAdjustmentRequest? _$v;

  int? _balanceCents;
  int? get balanceCents => _$this._balanceCents;
  set balanceCents(int? balanceCents) => _$this._balanceCents = balanceCents;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  YieldAdjustmentRequestBuilder() {
    YieldAdjustmentRequest._defaults(this);
  }

  YieldAdjustmentRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _balanceCents = $v.balanceCents;
      _date = $v.date;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(YieldAdjustmentRequest other) {
    _$v = other as _$YieldAdjustmentRequest;
  }

  @override
  void update(void Function(YieldAdjustmentRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  YieldAdjustmentRequest build() => _build();

  _$YieldAdjustmentRequest _build() {
    final _$result = _$v ??
        _$YieldAdjustmentRequest._(
          balanceCents: BuiltValueNullFieldError.checkNotNull(
              balanceCents, r'YieldAdjustmentRequest', 'balanceCents'),
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'YieldAdjustmentRequest', 'date'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
