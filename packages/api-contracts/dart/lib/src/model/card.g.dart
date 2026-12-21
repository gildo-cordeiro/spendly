// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CardBrandEnum _$cardBrandEnum_VISA = const CardBrandEnum._('VISA');
const CardBrandEnum _$cardBrandEnum_MASTERCARD =
    const CardBrandEnum._('MASTERCARD');
const CardBrandEnum _$cardBrandEnum_ELO = const CardBrandEnum._('ELO');
const CardBrandEnum _$cardBrandEnum_AMEX = const CardBrandEnum._('AMEX');
const CardBrandEnum _$cardBrandEnum_HIPERCARD =
    const CardBrandEnum._('HIPERCARD');
const CardBrandEnum _$cardBrandEnum_OTHER = const CardBrandEnum._('OTHER');

CardBrandEnum _$cardBrandEnumValueOf(String name) {
  switch (name) {
    case 'VISA':
      return _$cardBrandEnum_VISA;
    case 'MASTERCARD':
      return _$cardBrandEnum_MASTERCARD;
    case 'ELO':
      return _$cardBrandEnum_ELO;
    case 'AMEX':
      return _$cardBrandEnum_AMEX;
    case 'HIPERCARD':
      return _$cardBrandEnum_HIPERCARD;
    case 'OTHER':
      return _$cardBrandEnum_OTHER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CardBrandEnum> _$cardBrandEnumValues =
    BuiltSet<CardBrandEnum>(const <CardBrandEnum>[
  _$cardBrandEnum_VISA,
  _$cardBrandEnum_MASTERCARD,
  _$cardBrandEnum_ELO,
  _$cardBrandEnum_AMEX,
  _$cardBrandEnum_HIPERCARD,
  _$cardBrandEnum_OTHER,
]);

Serializer<CardBrandEnum> _$cardBrandEnumSerializer =
    _$CardBrandEnumSerializer();

class _$CardBrandEnumSerializer implements PrimitiveSerializer<CardBrandEnum> {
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
  final Iterable<Type> types = const <Type>[CardBrandEnum];
  @override
  final String wireName = 'CardBrandEnum';

  @override
  Object serialize(Serializers serializers, CardBrandEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CardBrandEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CardBrandEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Card extends Card {
  @override
  final bool archived;
  @override
  final CardBrandEnum brand;
  @override
  final int closingDay;
  @override
  final String color;
  @override
  final int dueDay;
  @override
  final String id;
  @override
  final String? lastDigits;
  @override
  final String name;

  factory _$Card([void Function(CardBuilder)? updates]) =>
      (CardBuilder()..update(updates))._build();

  _$Card._(
      {required this.archived,
      required this.brand,
      required this.closingDay,
      required this.color,
      required this.dueDay,
      required this.id,
      this.lastDigits,
      required this.name})
      : super._();
  @override
  Card rebuild(void Function(CardBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CardBuilder toBuilder() => CardBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Card &&
        archived == other.archived &&
        brand == other.brand &&
        closingDay == other.closingDay &&
        color == other.color &&
        dueDay == other.dueDay &&
        id == other.id &&
        lastDigits == other.lastDigits &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, archived.hashCode);
    _$hash = $jc(_$hash, brand.hashCode);
    _$hash = $jc(_$hash, closingDay.hashCode);
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jc(_$hash, dueDay.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, lastDigits.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Card')
          ..add('archived', archived)
          ..add('brand', brand)
          ..add('closingDay', closingDay)
          ..add('color', color)
          ..add('dueDay', dueDay)
          ..add('id', id)
          ..add('lastDigits', lastDigits)
          ..add('name', name))
        .toString();
  }
}

class CardBuilder implements Builder<Card, CardBuilder> {
  _$Card? _$v;

  bool? _archived;
  bool? get archived => _$this._archived;
  set archived(bool? archived) => _$this._archived = archived;

  CardBrandEnum? _brand;
  CardBrandEnum? get brand => _$this._brand;
  set brand(CardBrandEnum? brand) => _$this._brand = brand;

  int? _closingDay;
  int? get closingDay => _$this._closingDay;
  set closingDay(int? closingDay) => _$this._closingDay = closingDay;

  String? _color;
  String? get color => _$this._color;
  set color(String? color) => _$this._color = color;

  int? _dueDay;
  int? get dueDay => _$this._dueDay;
  set dueDay(int? dueDay) => _$this._dueDay = dueDay;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _lastDigits;
  String? get lastDigits => _$this._lastDigits;
  set lastDigits(String? lastDigits) => _$this._lastDigits = lastDigits;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  CardBuilder() {
    Card._defaults(this);
  }

  CardBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _archived = $v.archived;
      _brand = $v.brand;
      _closingDay = $v.closingDay;
      _color = $v.color;
      _dueDay = $v.dueDay;
      _id = $v.id;
      _lastDigits = $v.lastDigits;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Card other) {
    _$v = other as _$Card;
  }

  @override
  void update(void Function(CardBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Card build() => _build();

  _$Card _build() {
    final _$result = _$v ??
        _$Card._(
          archived: BuiltValueNullFieldError.checkNotNull(
              archived, r'Card', 'archived'),
          brand: BuiltValueNullFieldError.checkNotNull(brand, r'Card', 'brand'),
          closingDay: BuiltValueNullFieldError.checkNotNull(
              closingDay, r'Card', 'closingDay'),
          color: BuiltValueNullFieldError.checkNotNull(color, r'Card', 'color'),
          dueDay:
              BuiltValueNullFieldError.checkNotNull(dueDay, r'Card', 'dueDay'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'Card', 'id'),
          lastDigits: lastDigits,
          name: BuiltValueNullFieldError.checkNotNull(name, r'Card', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
