// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_invoice_detail.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CardInvoiceDetailStatusEnum _$cardInvoiceDetailStatusEnum_OPEN =
    const CardInvoiceDetailStatusEnum._('OPEN');
const CardInvoiceDetailStatusEnum _$cardInvoiceDetailStatusEnum_CLOSED =
    const CardInvoiceDetailStatusEnum._('CLOSED');
const CardInvoiceDetailStatusEnum _$cardInvoiceDetailStatusEnum_PAID =
    const CardInvoiceDetailStatusEnum._('PAID');

CardInvoiceDetailStatusEnum _$cardInvoiceDetailStatusEnumValueOf(String name) {
  switch (name) {
    case 'OPEN':
      return _$cardInvoiceDetailStatusEnum_OPEN;
    case 'CLOSED':
      return _$cardInvoiceDetailStatusEnum_CLOSED;
    case 'PAID':
      return _$cardInvoiceDetailStatusEnum_PAID;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CardInvoiceDetailStatusEnum>
    _$cardInvoiceDetailStatusEnumValues =
    BuiltSet<CardInvoiceDetailStatusEnum>(const <CardInvoiceDetailStatusEnum>[
  _$cardInvoiceDetailStatusEnum_OPEN,
  _$cardInvoiceDetailStatusEnum_CLOSED,
  _$cardInvoiceDetailStatusEnum_PAID,
]);

Serializer<CardInvoiceDetailStatusEnum>
    _$cardInvoiceDetailStatusEnumSerializer =
    _$CardInvoiceDetailStatusEnumSerializer();

class _$CardInvoiceDetailStatusEnumSerializer
    implements PrimitiveSerializer<CardInvoiceDetailStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'OPEN': 'OPEN',
    'CLOSED': 'CLOSED',
    'PAID': 'PAID',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'OPEN': 'OPEN',
    'CLOSED': 'CLOSED',
    'PAID': 'PAID',
  };

  @override
  final Iterable<Type> types = const <Type>[CardInvoiceDetailStatusEnum];
  @override
  final String wireName = 'CardInvoiceDetailStatusEnum';

  @override
  Object serialize(Serializers serializers, CardInvoiceDetailStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CardInvoiceDetailStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CardInvoiceDetailStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$CardInvoiceDetail extends CardInvoiceDetail {
  @override
  final int amountCents;
  @override
  final String cardId;
  @override
  final Date closingDate;
  @override
  final Date dueDate;
  @override
  final String month;
  @override
  final BuiltList<CardInvoicePurchase> purchases;
  @override
  final CardInvoiceDetailStatusEnum status;

  factory _$CardInvoiceDetail(
          [void Function(CardInvoiceDetailBuilder)? updates]) =>
      (CardInvoiceDetailBuilder()..update(updates))._build();

  _$CardInvoiceDetail._(
      {required this.amountCents,
      required this.cardId,
      required this.closingDate,
      required this.dueDate,
      required this.month,
      required this.purchases,
      required this.status})
      : super._();
  @override
  CardInvoiceDetail rebuild(void Function(CardInvoiceDetailBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CardInvoiceDetailBuilder toBuilder() =>
      CardInvoiceDetailBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CardInvoiceDetail &&
        amountCents == other.amountCents &&
        cardId == other.cardId &&
        closingDate == other.closingDate &&
        dueDate == other.dueDate &&
        month == other.month &&
        purchases == other.purchases &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, cardId.hashCode);
    _$hash = $jc(_$hash, closingDate.hashCode);
    _$hash = $jc(_$hash, dueDate.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, purchases.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CardInvoiceDetail')
          ..add('amountCents', amountCents)
          ..add('cardId', cardId)
          ..add('closingDate', closingDate)
          ..add('dueDate', dueDate)
          ..add('month', month)
          ..add('purchases', purchases)
          ..add('status', status))
        .toString();
  }
}

class CardInvoiceDetailBuilder
    implements Builder<CardInvoiceDetail, CardInvoiceDetailBuilder> {
  _$CardInvoiceDetail? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  String? _cardId;
  String? get cardId => _$this._cardId;
  set cardId(String? cardId) => _$this._cardId = cardId;

  Date? _closingDate;
  Date? get closingDate => _$this._closingDate;
  set closingDate(Date? closingDate) => _$this._closingDate = closingDate;

  Date? _dueDate;
  Date? get dueDate => _$this._dueDate;
  set dueDate(Date? dueDate) => _$this._dueDate = dueDate;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  ListBuilder<CardInvoicePurchase>? _purchases;
  ListBuilder<CardInvoicePurchase> get purchases =>
      _$this._purchases ??= ListBuilder<CardInvoicePurchase>();
  set purchases(ListBuilder<CardInvoicePurchase>? purchases) =>
      _$this._purchases = purchases;

  CardInvoiceDetailStatusEnum? _status;
  CardInvoiceDetailStatusEnum? get status => _$this._status;
  set status(CardInvoiceDetailStatusEnum? status) => _$this._status = status;

  CardInvoiceDetailBuilder() {
    CardInvoiceDetail._defaults(this);
  }

  CardInvoiceDetailBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _cardId = $v.cardId;
      _closingDate = $v.closingDate;
      _dueDate = $v.dueDate;
      _month = $v.month;
      _purchases = $v.purchases.toBuilder();
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CardInvoiceDetail other) {
    _$v = other as _$CardInvoiceDetail;
  }

  @override
  void update(void Function(CardInvoiceDetailBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CardInvoiceDetail build() => _build();

  _$CardInvoiceDetail _build() {
    _$CardInvoiceDetail _$result;
    try {
      _$result = _$v ??
          _$CardInvoiceDetail._(
            amountCents: BuiltValueNullFieldError.checkNotNull(
                amountCents, r'CardInvoiceDetail', 'amountCents'),
            cardId: BuiltValueNullFieldError.checkNotNull(
                cardId, r'CardInvoiceDetail', 'cardId'),
            closingDate: BuiltValueNullFieldError.checkNotNull(
                closingDate, r'CardInvoiceDetail', 'closingDate'),
            dueDate: BuiltValueNullFieldError.checkNotNull(
                dueDate, r'CardInvoiceDetail', 'dueDate'),
            month: BuiltValueNullFieldError.checkNotNull(
                month, r'CardInvoiceDetail', 'month'),
            purchases: purchases.build(),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'CardInvoiceDetail', 'status'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'purchases';
        purchases.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CardInvoiceDetail', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
