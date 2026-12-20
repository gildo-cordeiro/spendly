// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_method_share.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PaymentMethodSharePaymentMethodEnum
    _$paymentMethodSharePaymentMethodEnum_CREDIT =
    const PaymentMethodSharePaymentMethodEnum._('CREDIT');
const PaymentMethodSharePaymentMethodEnum
    _$paymentMethodSharePaymentMethodEnum_DEBIT =
    const PaymentMethodSharePaymentMethodEnum._('DEBIT');
const PaymentMethodSharePaymentMethodEnum
    _$paymentMethodSharePaymentMethodEnum_PIX =
    const PaymentMethodSharePaymentMethodEnum._('PIX');
const PaymentMethodSharePaymentMethodEnum
    _$paymentMethodSharePaymentMethodEnum_CASH =
    const PaymentMethodSharePaymentMethodEnum._('CASH');
const PaymentMethodSharePaymentMethodEnum
    _$paymentMethodSharePaymentMethodEnum_OTHER =
    const PaymentMethodSharePaymentMethodEnum._('OTHER');

PaymentMethodSharePaymentMethodEnum
    _$paymentMethodSharePaymentMethodEnumValueOf(String name) {
  switch (name) {
    case 'CREDIT':
      return _$paymentMethodSharePaymentMethodEnum_CREDIT;
    case 'DEBIT':
      return _$paymentMethodSharePaymentMethodEnum_DEBIT;
    case 'PIX':
      return _$paymentMethodSharePaymentMethodEnum_PIX;
    case 'CASH':
      return _$paymentMethodSharePaymentMethodEnum_CASH;
    case 'OTHER':
      return _$paymentMethodSharePaymentMethodEnum_OTHER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PaymentMethodSharePaymentMethodEnum>
    _$paymentMethodSharePaymentMethodEnumValues = BuiltSet<
        PaymentMethodSharePaymentMethodEnum>(const <PaymentMethodSharePaymentMethodEnum>[
  _$paymentMethodSharePaymentMethodEnum_CREDIT,
  _$paymentMethodSharePaymentMethodEnum_DEBIT,
  _$paymentMethodSharePaymentMethodEnum_PIX,
  _$paymentMethodSharePaymentMethodEnum_CASH,
  _$paymentMethodSharePaymentMethodEnum_OTHER,
]);

Serializer<PaymentMethodSharePaymentMethodEnum>
    _$paymentMethodSharePaymentMethodEnumSerializer =
    _$PaymentMethodSharePaymentMethodEnumSerializer();

class _$PaymentMethodSharePaymentMethodEnumSerializer
    implements PrimitiveSerializer<PaymentMethodSharePaymentMethodEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'CREDIT': 'CREDIT',
    'DEBIT': 'DEBIT',
    'PIX': 'PIX',
    'CASH': 'CASH',
    'OTHER': 'OTHER',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'CREDIT': 'CREDIT',
    'DEBIT': 'DEBIT',
    'PIX': 'PIX',
    'CASH': 'CASH',
    'OTHER': 'OTHER',
  };

  @override
  final Iterable<Type> types = const <Type>[
    PaymentMethodSharePaymentMethodEnum
  ];
  @override
  final String wireName = 'PaymentMethodSharePaymentMethodEnum';

  @override
  Object serialize(
          Serializers serializers, PaymentMethodSharePaymentMethodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PaymentMethodSharePaymentMethodEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PaymentMethodSharePaymentMethodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PaymentMethodShare extends PaymentMethodShare {
  @override
  final PaymentMethodSharePaymentMethodEnum paymentMethod;
  @override
  final int shareBasisPoints;
  @override
  final int totalCents;

  factory _$PaymentMethodShare(
          [void Function(PaymentMethodShareBuilder)? updates]) =>
      (PaymentMethodShareBuilder()..update(updates))._build();

  _$PaymentMethodShare._(
      {required this.paymentMethod,
      required this.shareBasisPoints,
      required this.totalCents})
      : super._();
  @override
  PaymentMethodShare rebuild(
          void Function(PaymentMethodShareBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PaymentMethodShareBuilder toBuilder() =>
      PaymentMethodShareBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PaymentMethodShare &&
        paymentMethod == other.paymentMethod &&
        shareBasisPoints == other.shareBasisPoints &&
        totalCents == other.totalCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, paymentMethod.hashCode);
    _$hash = $jc(_$hash, shareBasisPoints.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PaymentMethodShare')
          ..add('paymentMethod', paymentMethod)
          ..add('shareBasisPoints', shareBasisPoints)
          ..add('totalCents', totalCents))
        .toString();
  }
}

class PaymentMethodShareBuilder
    implements Builder<PaymentMethodShare, PaymentMethodShareBuilder> {
  _$PaymentMethodShare? _$v;

  PaymentMethodSharePaymentMethodEnum? _paymentMethod;
  PaymentMethodSharePaymentMethodEnum? get paymentMethod =>
      _$this._paymentMethod;
  set paymentMethod(PaymentMethodSharePaymentMethodEnum? paymentMethod) =>
      _$this._paymentMethod = paymentMethod;

  int? _shareBasisPoints;
  int? get shareBasisPoints => _$this._shareBasisPoints;
  set shareBasisPoints(int? shareBasisPoints) =>
      _$this._shareBasisPoints = shareBasisPoints;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  PaymentMethodShareBuilder() {
    PaymentMethodShare._defaults(this);
  }

  PaymentMethodShareBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _paymentMethod = $v.paymentMethod;
      _shareBasisPoints = $v.shareBasisPoints;
      _totalCents = $v.totalCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PaymentMethodShare other) {
    _$v = other as _$PaymentMethodShare;
  }

  @override
  void update(void Function(PaymentMethodShareBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PaymentMethodShare build() => _build();

  _$PaymentMethodShare _build() {
    final _$result = _$v ??
        _$PaymentMethodShare._(
          paymentMethod: BuiltValueNullFieldError.checkNotNull(
              paymentMethod, r'PaymentMethodShare', 'paymentMethod'),
          shareBasisPoints: BuiltValueNullFieldError.checkNotNull(
              shareBasisPoints, r'PaymentMethodShare', 'shareBasisPoints'),
          totalCents: BuiltValueNullFieldError.checkNotNull(
              totalCents, r'PaymentMethodShare', 'totalCents'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
