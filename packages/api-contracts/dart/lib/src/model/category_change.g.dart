// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_change.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CategoryChangeTrendEnum _$categoryChangeTrendEnum_UP =
    const CategoryChangeTrendEnum._('UP');
const CategoryChangeTrendEnum _$categoryChangeTrendEnum_DOWN =
    const CategoryChangeTrendEnum._('DOWN');
const CategoryChangeTrendEnum _$categoryChangeTrendEnum_SAME =
    const CategoryChangeTrendEnum._('SAME');
const CategoryChangeTrendEnum _$categoryChangeTrendEnum_NEW =
    const CategoryChangeTrendEnum._('NEW');
const CategoryChangeTrendEnum _$categoryChangeTrendEnum_NONE =
    const CategoryChangeTrendEnum._('NONE');

CategoryChangeTrendEnum _$categoryChangeTrendEnumValueOf(String name) {
  switch (name) {
    case 'UP':
      return _$categoryChangeTrendEnum_UP;
    case 'DOWN':
      return _$categoryChangeTrendEnum_DOWN;
    case 'SAME':
      return _$categoryChangeTrendEnum_SAME;
    case 'NEW':
      return _$categoryChangeTrendEnum_NEW;
    case 'NONE':
      return _$categoryChangeTrendEnum_NONE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CategoryChangeTrendEnum> _$categoryChangeTrendEnumValues =
    BuiltSet<CategoryChangeTrendEnum>(const <CategoryChangeTrendEnum>[
  _$categoryChangeTrendEnum_UP,
  _$categoryChangeTrendEnum_DOWN,
  _$categoryChangeTrendEnum_SAME,
  _$categoryChangeTrendEnum_NEW,
  _$categoryChangeTrendEnum_NONE,
]);

Serializer<CategoryChangeTrendEnum> _$categoryChangeTrendEnumSerializer =
    _$CategoryChangeTrendEnumSerializer();

class _$CategoryChangeTrendEnumSerializer
    implements PrimitiveSerializer<CategoryChangeTrendEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'UP': 'UP',
    'DOWN': 'DOWN',
    'SAME': 'SAME',
    'NEW': 'NEW',
    'NONE': 'NONE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'UP': 'UP',
    'DOWN': 'DOWN',
    'SAME': 'SAME',
    'NEW': 'NEW',
    'NONE': 'NONE',
  };

  @override
  final Iterable<Type> types = const <Type>[CategoryChangeTrendEnum];
  @override
  final String wireName = 'CategoryChangeTrendEnum';

  @override
  Object serialize(Serializers serializers, CategoryChangeTrendEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CategoryChangeTrendEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CategoryChangeTrendEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$CategoryChange extends CategoryChange {
  @override
  final Category category;
  @override
  final int? changeBasisPoints;
  @override
  final int differenceCents;
  @override
  final int previousTotalCents;
  @override
  final int totalCents;
  @override
  final CategoryChangeTrendEnum trend;

  factory _$CategoryChange([void Function(CategoryChangeBuilder)? updates]) =>
      (CategoryChangeBuilder()..update(updates))._build();

  _$CategoryChange._(
      {required this.category,
      this.changeBasisPoints,
      required this.differenceCents,
      required this.previousTotalCents,
      required this.totalCents,
      required this.trend})
      : super._();
  @override
  CategoryChange rebuild(void Function(CategoryChangeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CategoryChangeBuilder toBuilder() => CategoryChangeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CategoryChange &&
        category == other.category &&
        changeBasisPoints == other.changeBasisPoints &&
        differenceCents == other.differenceCents &&
        previousTotalCents == other.previousTotalCents &&
        totalCents == other.totalCents &&
        trend == other.trend;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, changeBasisPoints.hashCode);
    _$hash = $jc(_$hash, differenceCents.hashCode);
    _$hash = $jc(_$hash, previousTotalCents.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jc(_$hash, trend.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CategoryChange')
          ..add('category', category)
          ..add('changeBasisPoints', changeBasisPoints)
          ..add('differenceCents', differenceCents)
          ..add('previousTotalCents', previousTotalCents)
          ..add('totalCents', totalCents)
          ..add('trend', trend))
        .toString();
  }
}

class CategoryChangeBuilder
    implements Builder<CategoryChange, CategoryChangeBuilder> {
  _$CategoryChange? _$v;

  CategoryBuilder? _category;
  CategoryBuilder get category => _$this._category ??= CategoryBuilder();
  set category(CategoryBuilder? category) => _$this._category = category;

  int? _changeBasisPoints;
  int? get changeBasisPoints => _$this._changeBasisPoints;
  set changeBasisPoints(int? changeBasisPoints) =>
      _$this._changeBasisPoints = changeBasisPoints;

  int? _differenceCents;
  int? get differenceCents => _$this._differenceCents;
  set differenceCents(int? differenceCents) =>
      _$this._differenceCents = differenceCents;

  int? _previousTotalCents;
  int? get previousTotalCents => _$this._previousTotalCents;
  set previousTotalCents(int? previousTotalCents) =>
      _$this._previousTotalCents = previousTotalCents;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  CategoryChangeTrendEnum? _trend;
  CategoryChangeTrendEnum? get trend => _$this._trend;
  set trend(CategoryChangeTrendEnum? trend) => _$this._trend = trend;

  CategoryChangeBuilder() {
    CategoryChange._defaults(this);
  }

  CategoryChangeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _category = $v.category.toBuilder();
      _changeBasisPoints = $v.changeBasisPoints;
      _differenceCents = $v.differenceCents;
      _previousTotalCents = $v.previousTotalCents;
      _totalCents = $v.totalCents;
      _trend = $v.trend;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CategoryChange other) {
    _$v = other as _$CategoryChange;
  }

  @override
  void update(void Function(CategoryChangeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CategoryChange build() => _build();

  _$CategoryChange _build() {
    _$CategoryChange _$result;
    try {
      _$result = _$v ??
          _$CategoryChange._(
            category: category.build(),
            changeBasisPoints: changeBasisPoints,
            differenceCents: BuiltValueNullFieldError.checkNotNull(
                differenceCents, r'CategoryChange', 'differenceCents'),
            previousTotalCents: BuiltValueNullFieldError.checkNotNull(
                previousTotalCents, r'CategoryChange', 'previousTotalCents'),
            totalCents: BuiltValueNullFieldError.checkNotNull(
                totalCents, r'CategoryChange', 'totalCents'),
            trend: BuiltValueNullFieldError.checkNotNull(
                trend, r'CategoryChange', 'trend'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'category';
        category.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CategoryChange', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
