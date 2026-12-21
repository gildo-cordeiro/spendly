// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CardRequestBrandEnum _$cardRequestBrandEnum_VISA =
    const CardRequestBrandEnum._('VISA');
const CardRequestBrandEnum _$cardRequestBrandEnum_MASTERCARD =
    const CardRequestBrandEnum._('MASTERCARD');
const CardRequestBrandEnum _$cardRequestBrandEnum_ELO =
    const CardRequestBrandEnum._('ELO');
const CardRequestBrandEnum _$cardRequestBrandEnum_AMEX =
    const CardRequestBrandEnum._('AMEX');
const CardRequestBrandEnum _$cardRequestBrandEnum_HIPERCARD =
    const CardRequestBrandEnum._('HIPERCARD');
const CardRequestBrandEnum _$cardRequestBrandEnum_OTHER =
    const CardRequestBrandEnum._('OTHER');

CardRequestBrandEnum _$cardRequestBrandEnumValueOf(String name) {
  switch (name) {
    case 'VISA':
      return _$cardRequestBrandEnum_VISA;
    case 'MASTERCARD':
      return _$cardRequestBrandEnum_MASTERCARD;
    case 'ELO':
      return _$cardRequestBrandEnum_ELO;
    case 'AMEX':
      return _$cardRequestBrandEnum_AMEX;
    case 'HIPERCARD':
      return _$cardRequestBrandEnum_HIPERCARD;
    case 'OTHER':
      return _$cardRequestBrandEnum_OTHER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CardRequestBrandEnum> _$cardRequestBrandEnumValues =
    BuiltSet<CardRequestBrandEnum>(const <CardRequestBrandEnum>[
  _$cardRequestBrandEnum_VISA,
  _$cardRequestBrandEnum_MASTERCARD,
  _$cardRequestBrandEnum_ELO,
  _$cardRequestBrandEnum_AMEX,
  _$cardRequestBrandEnum_HIPERCARD,
  _$cardRequestBrandEnum_OTHER,
]);

Serializer<CardRequestBrandEnum> _$cardRequestBrandEnumSerializer =
    _$CardRequestBrandEnumSerializer();

class _$CardRequestBrandEnumSerializer
    implements PrimitiveSerializer<CardRequestBrandEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'VISA': 'VISA',
    'MASTERCARD': 'MASTERCARD',
    'ELO': 'ELO',
    'AMEX': 'AMEX',
    'HIPERCARD': 'HIPERCARD',
    'OTHER': 'OTHER',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'VISA': 'VISA',
    'MASTERCARD': 'MASTERCARD',
    'ELO': 'ELO',
    'AMEX': 'AMEX',
    'HIPERCARD': 'HIPERCARD',
    'OTHER': 'OTHER',
  };

  @override
  final Iterable<Type> types = const <Type>[CardRequestBrandEnum];
  @override
  final String wireName = 'CardRequestBrandEnum';

  @override
  Object serialize(Serializers serializers, CardRequestBrandEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CardRequestBrandEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CardRequestBrandEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$CardRequest extends CardRequest {
  @override
  final CardRequestBrandEnum brand;
  @override
  final int closingDay;
  @override
  final String color;
  @override
  final int dueDay;
  @override
  final String? lastDigits;
  @override
  final String name;

  factory _$CardRequest([void Function(CardRequestBuilder)? updates]) =>
      (CardRequestBuilder()..update(updates))._build();

  _$CardRequest._(
      {required this.brand,
      required this.closingDay,
      required this.color,
      required this.dueDay,
      this.lastDigits,
      required this.name})
      : super._();
  @override
  CardRequest rebuild(void Function(CardRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CardRequestBuilder toBuilder() => CardRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CardRequest &&
        brand == other.brand &&
        closingDay == other.closingDay &&
        color == other.color &&
        dueDay == other.dueDay &&
        lastDigits == other.lastDigits &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, brand.hashCode);
    _$hash = $jc(_$hash, closingDay.hashCode);
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jc(_$hash, dueDay.hashCode);
    _$hash = $jc(_$hash, lastDigits.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CardRequest')
          ..add('brand', brand)
          ..add('closingDay', closingDay)
          ..add('color', color)
          ..add('dueDay', dueDay)
          ..add('lastDigits', lastDigits)
          ..add('name', name))
        .toString();
  }
}

class CardRequestBuilder implements Builder<CardRequest, CardRequestBuilder> {
  _$CardRequest? _$v;

  CardRequestBrandEnum? _brand;
  CardRequestBrandEnum? get brand => _$this._brand;
  set brand(CardRequestBrandEnum? brand) => _$this._brand = brand;

  int? _closingDay;
  int? get closingDay => _$this._closingDay;
  set closingDay(int? closingDay) => _$this._closingDay = closingDay;

  String? _color;
  String? get color => _$this._color;
  set color(String? color) => _$this._color = color;

  int? _dueDay;
  int? get dueDay => _$this._dueDay;
  set dueDay(int? dueDay) => _$this._dueDay = dueDay;

  String? _lastDigits;
  String? get lastDigits => _$this._lastDigits;
  set lastDigits(String? lastDigits) => _$this._lastDigits = lastDigits;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  CardRequestBuilder() {
    CardRequest._defaults(this);
  }

  CardRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _brand = $v.brand;
      _closingDay = $v.closingDay;
      _color = $v.color;
      _dueDay = $v.dueDay;
      _lastDigits = $v.lastDigits;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CardRequest other) {
    _$v = other as _$CardRequest;
  }

  @override
  void update(void Function(CardRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CardRequest build() => _build();

  _$CardRequest _build() {
    final _$result = _$v ??
        _$CardRequest._(
          brand: BuiltValueNullFieldError.checkNotNull(
              brand, r'CardRequest', 'brand'),
          closingDay: BuiltValueNullFieldError.checkNotNull(
              closingDay, r'CardRequest', 'closingDay'),
          color: BuiltValueNullFieldError.checkNotNull(
              color, r'CardRequest', 'color'),
          dueDay: BuiltValueNullFieldError.checkNotNull(
              dueDay, r'CardRequest', 'dueDay'),
          lastDigits: lastDigits,
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'CardRequest', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
