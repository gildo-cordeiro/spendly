// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_payment.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SettlementPayment extends SettlementPayment {
  @override
  final int amountCents;
  @override
  final String id;
  @override
  final String month;
  @override
  final String? note;
  @override
  final SettlementPerson payer;
  @override
  final SettlementPerson receiver;
  @override
  final Date settledOn;

  factory _$SettlementPayment(
          [void Function(SettlementPaymentBuilder)? updates]) =>
      (SettlementPaymentBuilder()..update(updates))._build();

  _$SettlementPayment._(
      {required this.amountCents,
      required this.id,
      required this.month,
      this.note,
      required this.payer,
      required this.receiver,
      required this.settledOn})
      : super._();
  @override
  SettlementPayment rebuild(void Function(SettlementPaymentBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SettlementPaymentBuilder toBuilder() =>
      SettlementPaymentBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SettlementPayment &&
        amountCents == other.amountCents &&
        id == other.id &&
        month == other.month &&
        note == other.note &&
        payer == other.payer &&
        receiver == other.receiver &&
        settledOn == other.settledOn;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, payer.hashCode);
    _$hash = $jc(_$hash, receiver.hashCode);
    _$hash = $jc(_$hash, settledOn.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SettlementPayment')
          ..add('amountCents', amountCents)
          ..add('id', id)
          ..add('month', month)
          ..add('note', note)
          ..add('payer', payer)
          ..add('receiver', receiver)
          ..add('settledOn', settledOn))
        .toString();
  }
}

class SettlementPaymentBuilder
    implements Builder<SettlementPayment, SettlementPaymentBuilder> {
  _$SettlementPayment? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  SettlementPersonBuilder? _payer;
  SettlementPersonBuilder get payer =>
      _$this._payer ??= SettlementPersonBuilder();
  set payer(SettlementPersonBuilder? payer) => _$this._payer = payer;

  SettlementPersonBuilder? _receiver;
  SettlementPersonBuilder get receiver =>
      _$this._receiver ??= SettlementPersonBuilder();
  set receiver(SettlementPersonBuilder? receiver) =>
      _$this._receiver = receiver;

  Date? _settledOn;
  Date? get settledOn => _$this._settledOn;
  set settledOn(Date? settledOn) => _$this._settledOn = settledOn;

  SettlementPaymentBuilder() {
    SettlementPayment._defaults(this);
  }

  SettlementPaymentBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _id = $v.id;
      _month = $v.month;
      _note = $v.note;
      _payer = $v.payer.toBuilder();
      _receiver = $v.receiver.toBuilder();
      _settledOn = $v.settledOn;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SettlementPayment other) {
    _$v = other as _$SettlementPayment;
  }

  @override
  void update(void Function(SettlementPaymentBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SettlementPayment build() => _build();

  _$SettlementPayment _build() {
    _$SettlementPayment _$result;
    try {
      _$result = _$v ??
          _$SettlementPayment._(
            amountCents: BuiltValueNullFieldError.checkNotNull(
                amountCents, r'SettlementPayment', 'amountCents'),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'SettlementPayment', 'id'),
            month: BuiltValueNullFieldError.checkNotNull(
                month, r'SettlementPayment', 'month'),
            note: note,
            payer: payer.build(),
            receiver: receiver.build(),
            settledOn: BuiltValueNullFieldError.checkNotNull(
                settledOn, r'SettlementPayment', 'settledOn'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'payer';
        payer.build();
        _$failedField = 'receiver';
        receiver.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SettlementPayment', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
