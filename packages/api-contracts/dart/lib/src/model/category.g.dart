// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CategoryBudgetGroupEnum _$categoryBudgetGroupEnum_NEEDS =
    const CategoryBudgetGroupEnum._('NEEDS');
const CategoryBudgetGroupEnum _$categoryBudgetGroupEnum_WANTS =
    const CategoryBudgetGroupEnum._('WANTS');
const CategoryBudgetGroupEnum _$categoryBudgetGroupEnum_SAVINGS =
    const CategoryBudgetGroupEnum._('SAVINGS');
const CategoryBudgetGroupEnum _$categoryBudgetGroupEnum_UNCLASSIFIED =
    const CategoryBudgetGroupEnum._('UNCLASSIFIED');

CategoryBudgetGroupEnum _$categoryBudgetGroupEnumValueOf(String name) {
  switch (name) {
    case 'NEEDS':
      return _$categoryBudgetGroupEnum_NEEDS;
    case 'WANTS':
      return _$categoryBudgetGroupEnum_WANTS;
    case 'SAVINGS':
      return _$categoryBudgetGroupEnum_SAVINGS;
    case 'UNCLASSIFIED':
      return _$categoryBudgetGroupEnum_UNCLASSIFIED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CategoryBudgetGroupEnum> _$categoryBudgetGroupEnumValues =
    BuiltSet<CategoryBudgetGroupEnum>(const <CategoryBudgetGroupEnum>[
  _$categoryBudgetGroupEnum_NEEDS,
  _$categoryBudgetGroupEnum_WANTS,
  _$categoryBudgetGroupEnum_SAVINGS,
  _$categoryBudgetGroupEnum_UNCLASSIFIED,
]);

const CategoryKindEnum _$categoryKindEnum_EXPENSE =
    const CategoryKindEnum._('EXPENSE');
const CategoryKindEnum _$categoryKindEnum_INCOME =
    const CategoryKindEnum._('INCOME');

CategoryKindEnum _$categoryKindEnumValueOf(String name) {
  switch (name) {
    case 'EXPENSE':
      return _$categoryKindEnum_EXPENSE;
    case 'INCOME':
      return _$categoryKindEnum_INCOME;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CategoryKindEnum> _$categoryKindEnumValues =
    BuiltSet<CategoryKindEnum>(const <CategoryKindEnum>[
  _$categoryKindEnum_EXPENSE,
  _$categoryKindEnum_INCOME,
]);

Serializer<CategoryBudgetGroupEnum> _$categoryBudgetGroupEnumSerializer =
    _$CategoryBudgetGroupEnumSerializer();
Serializer<CategoryKindEnum> _$categoryKindEnumSerializer =
    _$CategoryKindEnumSerializer();

class _$CategoryBudgetGroupEnumSerializer
    implements PrimitiveSerializer<CategoryBudgetGroupEnum> {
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
  final Iterable<Type> types = const <Type>[CategoryBudgetGroupEnum];
  @override
  final String wireName = 'CategoryBudgetGroupEnum';

  @override
  Object serialize(Serializers serializers, CategoryBudgetGroupEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CategoryBudgetGroupEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CategoryBudgetGroupEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$CategoryKindEnumSerializer
    implements PrimitiveSerializer<CategoryKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'EXPENSE': 'EXPENSE',
    'INCOME': 'INCOME',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'EXPENSE': 'EXPENSE',
    'INCOME': 'INCOME',
  };

  @override
  final Iterable<Type> types = const <Type>[CategoryKindEnum];
  @override
  final String wireName = 'CategoryKindEnum';

  @override
  Object serialize(Serializers serializers, CategoryKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CategoryKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CategoryKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Category extends Category {
  @override
  final bool archived;
  @override
  final CategoryBudgetGroupEnum budgetGroup;
  @override
  final String color;
  @override
  final String icon;
  @override
  final String id;
  @override
  final CategoryKindEnum kind;
  @override
  final int? monthlyLimitCents;
  @override
  final String name;

  factory _$Category([void Function(CategoryBuilder)? updates]) =>
      (CategoryBuilder()..update(updates))._build();

  _$Category._(
      {required this.archived,
      required this.budgetGroup,
      required this.color,
      required this.icon,
      required this.id,
      required this.kind,
      this.monthlyLimitCents,
      required this.name})
      : super._();
  @override
  Category rebuild(void Function(CategoryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CategoryBuilder toBuilder() => CategoryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Category &&
        archived == other.archived &&
        budgetGroup == other.budgetGroup &&
        color == other.color &&
        icon == other.icon &&
        id == other.id &&
        kind == other.kind &&
        monthlyLimitCents == other.monthlyLimitCents &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, archived.hashCode);
    _$hash = $jc(_$hash, budgetGroup.hashCode);
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jc(_$hash, icon.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, monthlyLimitCents.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Category')
          ..add('archived', archived)
          ..add('budgetGroup', budgetGroup)
          ..add('color', color)
          ..add('icon', icon)
          ..add('id', id)
          ..add('kind', kind)
          ..add('monthlyLimitCents', monthlyLimitCents)
          ..add('name', name))
        .toString();
  }
}

class CategoryBuilder implements Builder<Category, CategoryBuilder> {
  _$Category? _$v;

  bool? _archived;
  bool? get archived => _$this._archived;
  set archived(bool? archived) => _$this._archived = archived;

  CategoryBudgetGroupEnum? _budgetGroup;
  CategoryBudgetGroupEnum? get budgetGroup => _$this._budgetGroup;
  set budgetGroup(CategoryBudgetGroupEnum? budgetGroup) =>
      _$this._budgetGroup = budgetGroup;

  String? _color;
  String? get color => _$this._color;
  set color(String? color) => _$this._color = color;

  String? _icon;
  String? get icon => _$this._icon;
  set icon(String? icon) => _$this._icon = icon;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  CategoryKindEnum? _kind;
  CategoryKindEnum? get kind => _$this._kind;
  set kind(CategoryKindEnum? kind) => _$this._kind = kind;

  int? _monthlyLimitCents;
  int? get monthlyLimitCents => _$this._monthlyLimitCents;
  set monthlyLimitCents(int? monthlyLimitCents) =>
      _$this._monthlyLimitCents = monthlyLimitCents;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  CategoryBuilder() {
    Category._defaults(this);
  }

  CategoryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _archived = $v.archived;
      _budgetGroup = $v.budgetGroup;
      _color = $v.color;
      _icon = $v.icon;
      _id = $v.id;
      _kind = $v.kind;
      _monthlyLimitCents = $v.monthlyLimitCents;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Category other) {
    _$v = other as _$Category;
  }

  @override
  void update(void Function(CategoryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Category build() => _build();

  _$Category _build() {
    final _$result = _$v ??
        _$Category._(
          archived: BuiltValueNullFieldError.checkNotNull(
              archived, r'Category', 'archived'),
          budgetGroup: BuiltValueNullFieldError.checkNotNull(
              budgetGroup, r'Category', 'budgetGroup'),
          color: BuiltValueNullFieldError.checkNotNull(
              color, r'Category', 'color'),
          icon:
              BuiltValueNullFieldError.checkNotNull(icon, r'Category', 'icon'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'Category', 'id'),
          kind:
              BuiltValueNullFieldError.checkNotNull(kind, r'Category', 'kind'),
          monthlyLimitCents: monthlyLimitCents,
          name:
              BuiltValueNullFieldError.checkNotNull(name, r'Category', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
