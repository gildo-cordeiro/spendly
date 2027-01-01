// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_invoice_purchase.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CardInvoicePurchase extends CardInvoicePurchase {
  @override
  final int amountCents;
  @override
  final Date date;
  @override
  final String description;
  @override
  final String expenseId;
  @override
  final int installmentCount;
  @override
  final int installmentNumber;
  @override
  final bool paid;
  @override
  final DateTime registeredAt;

  factory _$CardInvoicePurchase(
          [void Function(CardInvoicePurchaseBuilder)? updates]) =>
      (CardInvoicePurchaseBuilder()..update(updates))._build();

  _$CardInvoicePurchase._(
      {required this.amountCents,
      required this.date,
      required this.description,
      required this.expenseId,
      required this.installmentCount,
      required this.installmentNumber,
      required this.paid,
      required this.registeredAt})
      : super._();
  @override
  CardInvoicePurchase rebuild(
          void Function(CardInvoicePurchaseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CardInvoicePurchaseBuilder toBuilder() =>
      CardInvoicePurchaseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CardInvoicePurchase &&
        amountCents == other.amountCents &&
        date == other.date &&
        description == other.description &&
        expenseId == other.expenseId &&
        installmentCount == other.installmentCount &&
        installmentNumber == other.installmentNumber &&
        paid == other.paid &&
        registeredAt == other.registeredAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, expenseId.hashCode);
    _$hash = $jc(_$hash, installmentCount.hashCode);
    _$hash = $jc(_$hash, installmentNumber.hashCode);
    _$hash = $jc(_$hash, paid.hashCode);
    _$hash = $jc(_$hash, registeredAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CardInvoicePurchase')
          ..add('amountCents', amountCents)
          ..add('date', date)
          ..add('description', description)
          ..add('expenseId', expenseId)
          ..add('installmentCount', installmentCount)
          ..add('installmentNumber', installmentNumber)
          ..add('paid', paid)
          ..add('registeredAt', registeredAt))
        .toString();
  }
}

class CardInvoicePurchaseBuilder
    implements Builder<CardInvoicePurchase, CardInvoicePurchaseBuilder> {
  _$CardInvoicePurchase? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _expenseId;
  String? get expenseId => _$this._expenseId;
  set expenseId(String? expenseId) => _$this._expenseId = expenseId;

  int? _installmentCount;
  int? get installmentCount => _$this._installmentCount;
  set installmentCount(int? installmentCount) =>
      _$this._installmentCount = installmentCount;

  int? _installmentNumber;
  int? get installmentNumber => _$this._installmentNumber;
  set installmentNumber(int? installmentNumber) =>
      _$this._installmentNumber = installmentNumber;

  bool? _paid;
  bool? get paid => _$this._paid;
  set paid(bool? paid) => _$this._paid = paid;

  DateTime? _registeredAt;
  DateTime? get registeredAt => _$this._registeredAt;
  set registeredAt(DateTime? registeredAt) =>
      _$this._registeredAt = registeredAt;

  CardInvoicePurchaseBuilder() {
    CardInvoicePurchase._defaults(this);
  }

  CardInvoicePurchaseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _date = $v.date;
      _description = $v.description;
      _expenseId = $v.expenseId;
      _installmentCount = $v.installmentCount;
      _installmentNumber = $v.installmentNumber;
      _paid = $v.paid;
      _registeredAt = $v.registeredAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CardInvoicePurchase other) {
    _$v = other as _$CardInvoicePurchase;
  }

  @override
  void update(void Function(CardInvoicePurchaseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CardInvoicePurchase build() => _build();

  _$CardInvoicePurchase _build() {
    final _$result = _$v ??
        _$CardInvoicePurchase._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'CardInvoicePurchase', 'amountCents'),
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'CardInvoicePurchase', 'date'),
          description: BuiltValueNullFieldError.checkNotNull(
              description, r'CardInvoicePurchase', 'description'),
          expenseId: BuiltValueNullFieldError.checkNotNull(
              expenseId, r'CardInvoicePurchase', 'expenseId'),
          installmentCount: BuiltValueNullFieldError.checkNotNull(
              installmentCount, r'CardInvoicePurchase', 'installmentCount'),
          installmentNumber: BuiltValueNullFieldError.checkNotNull(
              installmentNumber, r'CardInvoicePurchase', 'installmentNumber'),
          paid: BuiltValueNullFieldError.checkNotNull(
              paid, r'CardInvoicePurchase', 'paid'),
          registeredAt: BuiltValueNullFieldError.checkNotNull(
              registeredAt, r'CardInvoicePurchase', 'registeredAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
