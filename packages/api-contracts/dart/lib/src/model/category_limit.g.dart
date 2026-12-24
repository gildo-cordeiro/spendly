// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_limit.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CategoryLimitStatusEnum _$categoryLimitStatusEnum_ON_TRACK =
    const CategoryLimitStatusEnum._('ON_TRACK');
const CategoryLimitStatusEnum _$categoryLimitStatusEnum_NEAR_LIMIT =
    const CategoryLimitStatusEnum._('NEAR_LIMIT');
const CategoryLimitStatusEnum _$categoryLimitStatusEnum_EXCEEDED =
    const CategoryLimitStatusEnum._('EXCEEDED');

CategoryLimitStatusEnum _$categoryLimitStatusEnumValueOf(String name) {
  switch (name) {
    case 'ON_TRACK':
      return _$categoryLimitStatusEnum_ON_TRACK;
    case 'NEAR_LIMIT':
      return _$categoryLimitStatusEnum_NEAR_LIMIT;
    case 'EXCEEDED':
      return _$categoryLimitStatusEnum_EXCEEDED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CategoryLimitStatusEnum> _$categoryLimitStatusEnumValues =
    BuiltSet<CategoryLimitStatusEnum>(const <CategoryLimitStatusEnum>[
  _$categoryLimitStatusEnum_ON_TRACK,
  _$categoryLimitStatusEnum_NEAR_LIMIT,
  _$categoryLimitStatusEnum_EXCEEDED,
]);

Serializer<CategoryLimitStatusEnum> _$categoryLimitStatusEnumSerializer =
    _$CategoryLimitStatusEnumSerializer();

class _$CategoryLimitStatusEnumSerializer
    implements PrimitiveSerializer<CategoryLimitStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ON_TRACK': 'ON_TRACK',
    'NEAR_LIMIT': 'NEAR_LIMIT',
    'EXCEEDED': 'EXCEEDED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ON_TRACK': 'ON_TRACK',
    'NEAR_LIMIT': 'NEAR_LIMIT',
    'EXCEEDED': 'EXCEEDED',
  };

  @override
  final Iterable<Type> types = const <Type>[CategoryLimitStatusEnum];
  @override
  final String wireName = 'CategoryLimitStatusEnum';

  @override
  Object serialize(Serializers serializers, CategoryLimitStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CategoryLimitStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CategoryLimitStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$CategoryLimit extends CategoryLimit {
  @override
  final int limitCents;
  @override
  final int remainingCents;
  @override
  final CategoryLimitStatusEnum status;
  @override
  final int usedBasisPoints;

  factory _$CategoryLimit([void Function(CategoryLimitBuilder)? updates]) =>
      (CategoryLimitBuilder()..update(updates))._build();

  _$CategoryLimit._(
      {required this.limitCents,
      required this.remainingCents,
      required this.status,
      required this.usedBasisPoints})
      : super._();
  @override
  CategoryLimit rebuild(void Function(CategoryLimitBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CategoryLimitBuilder toBuilder() => CategoryLimitBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CategoryLimit &&
        limitCents == other.limitCents &&
        remainingCents == other.remainingCents &&
        status == other.status &&
        usedBasisPoints == other.usedBasisPoints;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, limitCents.hashCode);
    _$hash = $jc(_$hash, remainingCents.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, usedBasisPoints.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CategoryLimit')
          ..add('limitCents', limitCents)
          ..add('remainingCents', remainingCents)
          ..add('status', status)
          ..add('usedBasisPoints', usedBasisPoints))
        .toString();
  }
}

class CategoryLimitBuilder
    implements Builder<CategoryLimit, CategoryLimitBuilder> {
  _$CategoryLimit? _$v;

  int? _limitCents;
  int? get limitCents => _$this._limitCents;
  set limitCents(int? limitCents) => _$this._limitCents = limitCents;

  int? _remainingCents;
  int? get remainingCents => _$this._remainingCents;
  set remainingCents(int? remainingCents) =>
      _$this._remainingCents = remainingCents;

  CategoryLimitStatusEnum? _status;
  CategoryLimitStatusEnum? get status => _$this._status;
  set status(CategoryLimitStatusEnum? status) => _$this._status = status;

  int? _usedBasisPoints;
  int? get usedBasisPoints => _$this._usedBasisPoints;
  set usedBasisPoints(int? usedBasisPoints) =>
      _$this._usedBasisPoints = usedBasisPoints;

  CategoryLimitBuilder() {
    CategoryLimit._defaults(this);
  }

  CategoryLimitBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _limitCents = $v.limitCents;
      _remainingCents = $v.remainingCents;
      _status = $v.status;
      _usedBasisPoints = $v.usedBasisPoints;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CategoryLimit other) {
    _$v = other as _$CategoryLimit;
  }

  @override
  void update(void Function(CategoryLimitBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CategoryLimit build() => _build();

  _$CategoryLimit _build() {
    final _$result = _$v ??
        _$CategoryLimit._(
          limitCents: BuiltValueNullFieldError.checkNotNull(
              limitCents, r'CategoryLimit', 'limitCents'),
          remainingCents: BuiltValueNullFieldError.checkNotNull(
              remainingCents, r'CategoryLimit', 'remainingCents'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'CategoryLimit', 'status'),
          usedBasisPoints: BuiltValueNullFieldError.checkNotNull(
              usedBasisPoints, r'CategoryLimit', 'usedBasisPoints'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
