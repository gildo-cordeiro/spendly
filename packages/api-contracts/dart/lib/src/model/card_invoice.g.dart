// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_invoice.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CardInvoice extends CardInvoice {
  @override
  final String cardId;
  @override
  final int installmentCount;
  @override
  final String month;

  factory _$CardInvoice([void Function(CardInvoiceBuilder)? updates]) =>
      (CardInvoiceBuilder()..update(updates))._build();

  _$CardInvoice._(
      {required this.cardId,
      required this.installmentCount,
      required this.month})
      : super._();
  @override
  CardInvoice rebuild(void Function(CardInvoiceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CardInvoiceBuilder toBuilder() => CardInvoiceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CardInvoice &&
        cardId == other.cardId &&
        installmentCount == other.installmentCount &&
        month == other.month;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, cardId.hashCode);
    _$hash = $jc(_$hash, installmentCount.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CardInvoice')
          ..add('cardId', cardId)
          ..add('installmentCount', installmentCount)
          ..add('month', month))
        .toString();
  }
}

class CardInvoiceBuilder implements Builder<CardInvoice, CardInvoiceBuilder> {
  _$CardInvoice? _$v;

  String? _cardId;
  String? get cardId => _$this._cardId;
  set cardId(String? cardId) => _$this._cardId = cardId;

  int? _installmentCount;
  int? get installmentCount => _$this._installmentCount;
  set installmentCount(int? installmentCount) =>
      _$this._installmentCount = installmentCount;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  CardInvoiceBuilder() {
    CardInvoice._defaults(this);
  }

  CardInvoiceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _cardId = $v.cardId;
      _installmentCount = $v.installmentCount;
      _month = $v.month;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CardInvoice other) {
    _$v = other as _$CardInvoice;
  }

  @override
  void update(void Function(CardInvoiceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CardInvoice build() => _build();

  _$CardInvoice _build() {
    final _$result = _$v ??
        _$CardInvoice._(
          cardId: BuiltValueNullFieldError.checkNotNull(
              cardId, r'CardInvoice', 'cardId'),
          installmentCount: BuiltValueNullFieldError.checkNotNull(
              installmentCount, r'CardInvoice', 'installmentCount'),
          month: BuiltValueNullFieldError.checkNotNull(
              month, r'CardInvoice', 'month'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
