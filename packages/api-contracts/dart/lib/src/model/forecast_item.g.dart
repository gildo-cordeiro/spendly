// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forecast_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ForecastItem extends ForecastItem {
  @override
  final int amountCents;
  @override
  final Category category;
  @override
  final String description;
  @override
  final Date dueDate;
  @override
  final String expenseId;
  @override
  final bool fixed;

  factory _$ForecastItem([void Function(ForecastItemBuilder)? updates]) =>
      (ForecastItemBuilder()..update(updates))._build();

  _$ForecastItem._(
      {required this.amountCents,
      required this.category,
      required this.description,
      required this.dueDate,
      required this.expenseId,
      required this.fixed})
      : super._();
  @override
  ForecastItem rebuild(void Function(ForecastItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ForecastItemBuilder toBuilder() => ForecastItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ForecastItem &&
        amountCents == other.amountCents &&
        category == other.category &&
        description == other.description &&
        dueDate == other.dueDate &&
        expenseId == other.expenseId &&
        fixed == other.fixed;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, dueDate.hashCode);
    _$hash = $jc(_$hash, expenseId.hashCode);
    _$hash = $jc(_$hash, fixed.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ForecastItem')
          ..add('amountCents', amountCents)
          ..add('category', category)
          ..add('description', description)
          ..add('dueDate', dueDate)
          ..add('expenseId', expenseId)
          ..add('fixed', fixed))
        .toString();
  }
}

class ForecastItemBuilder
    implements Builder<ForecastItem, ForecastItemBuilder> {
  _$ForecastItem? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  CategoryBuilder? _category;
  CategoryBuilder get category => _$this._category ??= CategoryBuilder();
  set category(CategoryBuilder? category) => _$this._category = category;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  Date? _dueDate;
  Date? get dueDate => _$this._dueDate;
  set dueDate(Date? dueDate) => _$this._dueDate = dueDate;

  String? _expenseId;
  String? get expenseId => _$this._expenseId;
  set expenseId(String? expenseId) => _$this._expenseId = expenseId;

  bool? _fixed;
  bool? get fixed => _$this._fixed;
  set fixed(bool? fixed) => _$this._fixed = fixed;

  ForecastItemBuilder() {
    ForecastItem._defaults(this);
  }

  ForecastItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _category = $v.category.toBuilder();
      _description = $v.description;
      _dueDate = $v.dueDate;
      _expenseId = $v.expenseId;
      _fixed = $v.fixed;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ForecastItem other) {
    _$v = other as _$ForecastItem;
  }

  @override
  void update(void Function(ForecastItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ForecastItem build() => _build();

  _$ForecastItem _build() {
    _$ForecastItem _$result;
    try {
      _$result = _$v ??
          _$ForecastItem._(
            amountCents: BuiltValueNullFieldError.checkNotNull(
                amountCents, r'ForecastItem', 'amountCents'),
            category: category.build(),
            description: BuiltValueNullFieldError.checkNotNull(
                description, r'ForecastItem', 'description'),
            dueDate: BuiltValueNullFieldError.checkNotNull(
                dueDate, r'ForecastItem', 'dueDate'),
            expenseId: BuiltValueNullFieldError.checkNotNull(
                expenseId, r'ForecastItem', 'expenseId'),
            fixed: BuiltValueNullFieldError.checkNotNull(
                fixed, r'ForecastItem', 'fixed'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'category';
        category.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ForecastItem', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
