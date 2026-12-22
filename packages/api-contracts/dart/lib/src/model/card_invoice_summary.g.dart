// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_invoice_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CardInvoiceSummary extends CardInvoiceSummary {
  @override
  final int amountCents;
  @override
  final String cardId;
  @override
  final Date dueDate;
  @override
  final String month;
  @override
  final bool paid;

  factory _$CardInvoiceSummary(
          [void Function(CardInvoiceSummaryBuilder)? updates]) =>
      (CardInvoiceSummaryBuilder()..update(updates))._build();

  _$CardInvoiceSummary._(
      {required this.amountCents,
      required this.cardId,
      required this.dueDate,
      required this.month,
      required this.paid})
      : super._();
  @override
  CardInvoiceSummary rebuild(
          void Function(CardInvoiceSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CardInvoiceSummaryBuilder toBuilder() =>
      CardInvoiceSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CardInvoiceSummary &&
        amountCents == other.amountCents &&
        cardId == other.cardId &&
        dueDate == other.dueDate &&
        month == other.month &&
        paid == other.paid;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, cardId.hashCode);
    _$hash = $jc(_$hash, dueDate.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, paid.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CardInvoiceSummary')
          ..add('amountCents', amountCents)
          ..add('cardId', cardId)
          ..add('dueDate', dueDate)
          ..add('month', month)
          ..add('paid', paid))
        .toString();
  }
}

class CardInvoiceSummaryBuilder
    implements Builder<CardInvoiceSummary, CardInvoiceSummaryBuilder> {
  _$CardInvoiceSummary? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  String? _cardId;
  String? get cardId => _$this._cardId;
  set cardId(String? cardId) => _$this._cardId = cardId;

  Date? _dueDate;
  Date? get dueDate => _$this._dueDate;
  set dueDate(Date? dueDate) => _$this._dueDate = dueDate;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  bool? _paid;
  bool? get paid => _$this._paid;
  set paid(bool? paid) => _$this._paid = paid;

  CardInvoiceSummaryBuilder() {
    CardInvoiceSummary._defaults(this);
  }

  CardInvoiceSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _cardId = $v.cardId;
      _dueDate = $v.dueDate;
      _month = $v.month;
      _paid = $v.paid;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CardInvoiceSummary other) {
    _$v = other as _$CardInvoiceSummary;
  }

  @override
  void update(void Function(CardInvoiceSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CardInvoiceSummary build() => _build();

  _$CardInvoiceSummary _build() {
    final _$result = _$v ??
        _$CardInvoiceSummary._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'CardInvoiceSummary', 'amountCents'),
          cardId: BuiltValueNullFieldError.checkNotNull(
              cardId, r'CardInvoiceSummary', 'cardId'),
          dueDate: BuiltValueNullFieldError.checkNotNull(
              dueDate, r'CardInvoiceSummary', 'dueDate'),
          month: BuiltValueNullFieldError.checkNotNull(
              month, r'CardInvoiceSummary', 'month'),
          paid: BuiltValueNullFieldError.checkNotNull(
              paid, r'CardInvoiceSummary', 'paid'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
