// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CategoryRequestBudgetGroupEnum _$categoryRequestBudgetGroupEnum_NEEDS =
    const CategoryRequestBudgetGroupEnum._('NEEDS');
const CategoryRequestBudgetGroupEnum _$categoryRequestBudgetGroupEnum_WANTS =
    const CategoryRequestBudgetGroupEnum._('WANTS');
const CategoryRequestBudgetGroupEnum _$categoryRequestBudgetGroupEnum_SAVINGS =
    const CategoryRequestBudgetGroupEnum._('SAVINGS');
const CategoryRequestBudgetGroupEnum
    _$categoryRequestBudgetGroupEnum_UNCLASSIFIED =
    const CategoryRequestBudgetGroupEnum._('UNCLASSIFIED');

CategoryRequestBudgetGroupEnum _$categoryRequestBudgetGroupEnumValueOf(
    String name) {
  switch (name) {
    case 'NEEDS':
      return _$categoryRequestBudgetGroupEnum_NEEDS;
    case 'WANTS':
      return _$categoryRequestBudgetGroupEnum_WANTS;
    case 'SAVINGS':
      return _$categoryRequestBudgetGroupEnum_SAVINGS;
    case 'UNCLASSIFIED':
      return _$categoryRequestBudgetGroupEnum_UNCLASSIFIED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CategoryRequestBudgetGroupEnum>
    _$categoryRequestBudgetGroupEnumValues = BuiltSet<
        CategoryRequestBudgetGroupEnum>(const <CategoryRequestBudgetGroupEnum>[
  _$categoryRequestBudgetGroupEnum_NEEDS,
  _$categoryRequestBudgetGroupEnum_WANTS,
  _$categoryRequestBudgetGroupEnum_SAVINGS,
  _$categoryRequestBudgetGroupEnum_UNCLASSIFIED,
]);

const CategoryRequestKindEnum _$categoryRequestKindEnum_EXPENSE =
    const CategoryRequestKindEnum._('EXPENSE');
const CategoryRequestKindEnum _$categoryRequestKindEnum_INCOME =
    const CategoryRequestKindEnum._('INCOME');

CategoryRequestKindEnum _$categoryRequestKindEnumValueOf(String name) {
  switch (name) {
    case 'EXPENSE':
      return _$categoryRequestKindEnum_EXPENSE;
    case 'INCOME':
      return _$categoryRequestKindEnum_INCOME;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CategoryRequestKindEnum> _$categoryRequestKindEnumValues =
    BuiltSet<CategoryRequestKindEnum>(const <CategoryRequestKindEnum>[
  _$categoryRequestKindEnum_EXPENSE,
  _$categoryRequestKindEnum_INCOME,
]);

Serializer<CategoryRequestBudgetGroupEnum>
    _$categoryRequestBudgetGroupEnumSerializer =
    _$CategoryRequestBudgetGroupEnumSerializer();
Serializer<CategoryRequestKindEnum> _$categoryRequestKindEnumSerializer =
    _$CategoryRequestKindEnumSerializer();

class _$CategoryRequestBudgetGroupEnumSerializer
    implements PrimitiveSerializer<CategoryRequestBudgetGroupEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'NEEDS': 'NEEDS',
    'WANTS': 'WANTS',
    'SAVINGS': 'SAVINGS',
    'UNCLASSIFIED': 'UNCLASSIFIED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'NEEDS': 'NEEDS',
    'WANTS': 'WANTS',
    'SAVINGS': 'SAVINGS',
    'UNCLASSIFIED': 'UNCLASSIFIED',
  };

  @override
  final Iterable<Type> types = const <Type>[CategoryRequestBudgetGroupEnum];
  @override
  final String wireName = 'CategoryRequestBudgetGroupEnum';

  @override
  Object serialize(
          Serializers serializers, CategoryRequestBudgetGroupEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CategoryRequestBudgetGroupEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CategoryRequestBudgetGroupEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$CategoryRequestKindEnumSerializer
    implements PrimitiveSerializer<CategoryRequestKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'EXPENSE': 'EXPENSE',
    'INCOME': 'INCOME',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'EXPENSE': 'EXPENSE',
    'INCOME': 'INCOME',
  };

  @override
  final Iterable<Type> types = const <Type>[CategoryRequestKindEnum];
  @override
  final String wireName = 'CategoryRequestKindEnum';

  @override
  Object serialize(Serializers serializers, CategoryRequestKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CategoryRequestKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CategoryRequestKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$CategoryRequest extends CategoryRequest {
  @override
  final CategoryRequestBudgetGroupEnum? budgetGroup;
  @override
  final String color;
  @override
  final String icon;
  @override
  final CategoryRequestKindEnum? kind;
  @override
  final int? monthlyLimitCents;
  @override
  final String name;

  factory _$CategoryRequest([void Function(CategoryRequestBuilder)? updates]) =>
      (CategoryRequestBuilder()..update(updates))._build();

  _$CategoryRequest._(
      {this.budgetGroup,
      required this.color,
      required this.icon,
      this.kind,
      this.monthlyLimitCents,
      required this.name})
      : super._();
  @override
  CategoryRequest rebuild(void Function(CategoryRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CategoryRequestBuilder toBuilder() => CategoryRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CategoryRequest &&
        budgetGroup == other.budgetGroup &&
        color == other.color &&
        icon == other.icon &&
        kind == other.kind &&
        monthlyLimitCents == other.monthlyLimitCents &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, budgetGroup.hashCode);
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jc(_$hash, icon.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, monthlyLimitCents.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CategoryRequest')
          ..add('budgetGroup', budgetGroup)
          ..add('color', color)
          ..add('icon', icon)
          ..add('kind', kind)
          ..add('monthlyLimitCents', monthlyLimitCents)
          ..add('name', name))
        .toString();
  }
}

class CategoryRequestBuilder
    implements Builder<CategoryRequest, CategoryRequestBuilder> {
  _$CategoryRequest? _$v;

  CategoryRequestBudgetGroupEnum? _budgetGroup;
  CategoryRequestBudgetGroupEnum? get budgetGroup => _$this._budgetGroup;
  set budgetGroup(CategoryRequestBudgetGroupEnum? budgetGroup) =>
      _$this._budgetGroup = budgetGroup;

  String? _color;
  String? get color => _$this._color;
  set color(String? color) => _$this._color = color;

  String? _icon;
  String? get icon => _$this._icon;
  set icon(String? icon) => _$this._icon = icon;

  CategoryRequestKindEnum? _kind;
  CategoryRequestKindEnum? get kind => _$this._kind;
  set kind(CategoryRequestKindEnum? kind) => _$this._kind = kind;

  int? _monthlyLimitCents;
  int? get monthlyLimitCents => _$this._monthlyLimitCents;
  set monthlyLimitCents(int? monthlyLimitCents) =>
      _$this._monthlyLimitCents = monthlyLimitCents;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  CategoryRequestBuilder() {
    CategoryRequest._defaults(this);
  }

  CategoryRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _budgetGroup = $v.budgetGroup;
      _color = $v.color;
      _icon = $v.icon;
      _kind = $v.kind;
      _monthlyLimitCents = $v.monthlyLimitCents;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CategoryRequest other) {
    _$v = other as _$CategoryRequest;
  }

  @override
  void update(void Function(CategoryRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CategoryRequest build() => _build();

  _$CategoryRequest _build() {
    final _$result = _$v ??
        _$CategoryRequest._(
          budgetGroup: budgetGroup,
          color: BuiltValueNullFieldError.checkNotNull(
              color, r'CategoryRequest', 'color'),
          icon: BuiltValueNullFieldError.checkNotNull(
              icon, r'CategoryRequest', 'icon'),
          kind: kind,
          monthlyLimitCents: monthlyLimitCents,
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'CategoryRequest', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
