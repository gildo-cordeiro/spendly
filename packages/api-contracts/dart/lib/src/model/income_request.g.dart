// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const IncomeRequestRecurringScopeEnum _$incomeRequestRecurringScopeEnum_THIS =
    const IncomeRequestRecurringScopeEnum._('THIS');
const IncomeRequestRecurringScopeEnum
    _$incomeRequestRecurringScopeEnum_THIS_AND_FOLLOWING =
    const IncomeRequestRecurringScopeEnum._('THIS_AND_FOLLOWING');

IncomeRequestRecurringScopeEnum _$incomeRequestRecurringScopeEnumValueOf(
    String name) {
  switch (name) {
    case 'THIS':
      return _$incomeRequestRecurringScopeEnum_THIS;
    case 'THIS_AND_FOLLOWING':
      return _$incomeRequestRecurringScopeEnum_THIS_AND_FOLLOWING;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<IncomeRequestRecurringScopeEnum>
    _$incomeRequestRecurringScopeEnumValues = BuiltSet<
        IncomeRequestRecurringScopeEnum>(const <IncomeRequestRecurringScopeEnum>[
  _$incomeRequestRecurringScopeEnum_THIS,
  _$incomeRequestRecurringScopeEnum_THIS_AND_FOLLOWING,
]);

Serializer<IncomeRequestRecurringScopeEnum>
    _$incomeRequestRecurringScopeEnumSerializer =
    _$IncomeRequestRecurringScopeEnumSerializer();

class _$IncomeRequestRecurringScopeEnumSerializer
    implements PrimitiveSerializer<IncomeRequestRecurringScopeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'THIS': 'THIS',
    'THIS_AND_FOLLOWING': 'THIS_AND_FOLLOWING',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'THIS': 'THIS',
    'THIS_AND_FOLLOWING': 'THIS_AND_FOLLOWING',
  };

  @override
  final Iterable<Type> types = const <Type>[IncomeRequestRecurringScopeEnum];
  @override
  final String wireName = 'IncomeRequestRecurringScopeEnum';

  @override
  Object serialize(
          Serializers serializers, IncomeRequestRecurringScopeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  IncomeRequestRecurringScopeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      IncomeRequestRecurringScopeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$IncomeRequest extends IncomeRequest {
  @override
  final int amountCents;
  @override
  final String? categoryId;
  @override
  final Date date;
  @override
  final String description;
  @override
  final bool? recurring;
  @override
  final IncomeRequestRecurringScopeEnum? recurringScope;
  @override
  final String? recurringUntil;
  @override
  final String? referenceMonth;

  factory _$IncomeRequest([void Function(IncomeRequestBuilder)? updates]) =>
      (IncomeRequestBuilder()..update(updates))._build();

  _$IncomeRequest._(
      {required this.amountCents,
      this.categoryId,
      required this.date,
      required this.description,
      this.recurring,
      this.recurringScope,
      this.recurringUntil,
      this.referenceMonth})
      : super._();
  @override
  IncomeRequest rebuild(void Function(IncomeRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IncomeRequestBuilder toBuilder() => IncomeRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IncomeRequest &&
        amountCents == other.amountCents &&
        categoryId == other.categoryId &&
        date == other.date &&
        description == other.description &&
        recurring == other.recurring &&
        recurringScope == other.recurringScope &&
        recurringUntil == other.recurringUntil &&
        referenceMonth == other.referenceMonth;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, categoryId.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, recurring.hashCode);
    _$hash = $jc(_$hash, recurringScope.hashCode);
    _$hash = $jc(_$hash, recurringUntil.hashCode);
    _$hash = $jc(_$hash, referenceMonth.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IncomeRequest')
          ..add('amountCents', amountCents)
          ..add('categoryId', categoryId)
          ..add('date', date)
          ..add('description', description)
          ..add('recurring', recurring)
          ..add('recurringScope', recurringScope)
          ..add('recurringUntil', recurringUntil)
          ..add('referenceMonth', referenceMonth))
        .toString();
  }
}

class IncomeRequestBuilder
    implements Builder<IncomeRequest, IncomeRequestBuilder> {
  _$IncomeRequest? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  String? _categoryId;
  String? get categoryId => _$this._categoryId;
  set categoryId(String? categoryId) => _$this._categoryId = categoryId;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  bool? _recurring;
  bool? get recurring => _$this._recurring;
  set recurring(bool? recurring) => _$this._recurring = recurring;

  IncomeRequestRecurringScopeEnum? _recurringScope;
  IncomeRequestRecurringScopeEnum? get recurringScope => _$this._recurringScope;
  set recurringScope(IncomeRequestRecurringScopeEnum? recurringScope) =>
      _$this._recurringScope = recurringScope;

  String? _recurringUntil;
  String? get recurringUntil => _$this._recurringUntil;
  set recurringUntil(String? recurringUntil) =>
      _$this._recurringUntil = recurringUntil;

  String? _referenceMonth;
  String? get referenceMonth => _$this._referenceMonth;
  set referenceMonth(String? referenceMonth) =>
      _$this._referenceMonth = referenceMonth;

  IncomeRequestBuilder() {
    IncomeRequest._defaults(this);
  }

  IncomeRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _categoryId = $v.categoryId;
      _date = $v.date;
      _description = $v.description;
      _recurring = $v.recurring;
      _recurringScope = $v.recurringScope;
      _recurringUntil = $v.recurringUntil;
      _referenceMonth = $v.referenceMonth;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IncomeRequest other) {
    _$v = other as _$IncomeRequest;
  }

  @override
  void update(void Function(IncomeRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IncomeRequest build() => _build();

  _$IncomeRequest _build() {
    final _$result = _$v ??
        _$IncomeRequest._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'IncomeRequest', 'amountCents'),
          categoryId: categoryId,
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'IncomeRequest', 'date'),
          description: BuiltValueNullFieldError.checkNotNull(
              description, r'IncomeRequest', 'description'),
          recurring: recurring,
          recurringScope: recurringScope,
          recurringUntil: recurringUntil,
          referenceMonth: referenceMonth,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
