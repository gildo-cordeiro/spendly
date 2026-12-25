// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_payment_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SettlementPaymentRequest extends SettlementPaymentRequest {
  @override
  final int amountCents;
  @override
  final String month;
  @override
  final String? note;
  @override
  final String payerId;
  @override
  final Date settledOn;

  factory _$SettlementPaymentRequest(
          [void Function(SettlementPaymentRequestBuilder)? updates]) =>
      (SettlementPaymentRequestBuilder()..update(updates))._build();

  _$SettlementPaymentRequest._(
      {required this.amountCents,
      required this.month,
      this.note,
      required this.payerId,
      required this.settledOn})
      : super._();
  @override
  SettlementPaymentRequest rebuild(
          void Function(SettlementPaymentRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SettlementPaymentRequestBuilder toBuilder() =>
      SettlementPaymentRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SettlementPaymentRequest &&
        amountCents == other.amountCents &&
        month == other.month &&
        note == other.note &&
        payerId == other.payerId &&
        settledOn == other.settledOn;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, payerId.hashCode);
    _$hash = $jc(_$hash, settledOn.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SettlementPaymentRequest')
          ..add('amountCents', amountCents)
          ..add('month', month)
          ..add('note', note)
          ..add('payerId', payerId)
          ..add('settledOn', settledOn))
        .toString();
  }
}

class SettlementPaymentRequestBuilder
    implements
        Builder<SettlementPaymentRequest, SettlementPaymentRequestBuilder> {
  _$SettlementPaymentRequest? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  String? _payerId;
  String? get payerId => _$this._payerId;
  set payerId(String? payerId) => _$this._payerId = payerId;

  Date? _settledOn;
  Date? get settledOn => _$this._settledOn;
  set settledOn(Date? settledOn) => _$this._settledOn = settledOn;

  SettlementPaymentRequestBuilder() {
    SettlementPaymentRequest._defaults(this);
  }

  SettlementPaymentRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _month = $v.month;
      _note = $v.note;
      _payerId = $v.payerId;
      _settledOn = $v.settledOn;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SettlementPaymentRequest other) {
    _$v = other as _$SettlementPaymentRequest;
  }

  @override
  void update(void Function(SettlementPaymentRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SettlementPaymentRequest build() => _build();

  _$SettlementPaymentRequest _build() {
    final _$result = _$v ??
        _$SettlementPaymentRequest._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'SettlementPaymentRequest', 'amountCents'),
          month: BuiltValueNullFieldError.checkNotNull(
              month, r'SettlementPaymentRequest', 'month'),
          note: note,
          payerId: BuiltValueNullFieldError.checkNotNull(
              payerId, r'SettlementPaymentRequest', 'payerId'),
          settledOn: BuiltValueNullFieldError.checkNotNull(
              settledOn, r'SettlementPaymentRequest', 'settledOn'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
