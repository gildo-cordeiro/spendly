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

Serializer<CategoryRequestBudgetGroupEnum>
    _$categoryRequestBudgetGroupEnumSerializer =
    _$CategoryRequestBudgetGroupEnumSerializer();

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

class _$CategoryRequest extends CategoryRequest {
  @override
  final CategoryRequestBudgetGroupEnum budgetGroup;
  @override
  final String color;
  @override
  final String icon;
  @override
  final String name;

  factory _$CategoryRequest([void Function(CategoryRequestBuilder)? updates]) =>
      (CategoryRequestBuilder()..update(updates))._build();

  _$CategoryRequest._(
      {required this.budgetGroup,
      required this.color,
      required this.icon,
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
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, budgetGroup.hashCode);
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jc(_$hash, icon.hashCode);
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
          budgetGroup: BuiltValueNullFieldError.checkNotNull(
              budgetGroup, r'CategoryRequest', 'budgetGroup'),
          color: BuiltValueNullFieldError.checkNotNull(
              color, r'CategoryRequest', 'color'),
          icon: BuiltValueNullFieldError.checkNotNull(
              icon, r'CategoryRequest', 'icon'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'CategoryRequest', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
