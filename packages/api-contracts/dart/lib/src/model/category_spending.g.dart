// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_spending.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CategorySpending extends CategorySpending {
  @override
  final Category category;
  @override
  final CategoryLimit? limit;
  @override
  final int totalCents;

  factory _$CategorySpending(
          [void Function(CategorySpendingBuilder)? updates]) =>
      (CategorySpendingBuilder()..update(updates))._build();

  _$CategorySpending._(
      {required this.category, this.limit, required this.totalCents})
      : super._();
  @override
  CategorySpending rebuild(void Function(CategorySpendingBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CategorySpendingBuilder toBuilder() =>
      CategorySpendingBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CategorySpending &&
        category == other.category &&
        limit == other.limit &&
        totalCents == other.totalCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, limit.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CategorySpending')
          ..add('category', category)
          ..add('limit', limit)
          ..add('totalCents', totalCents))
        .toString();
  }
}

class CategorySpendingBuilder
    implements Builder<CategorySpending, CategorySpendingBuilder> {
  _$CategorySpending? _$v;

  CategoryBuilder? _category;
  CategoryBuilder get category => _$this._category ??= CategoryBuilder();
  set category(CategoryBuilder? category) => _$this._category = category;

  CategoryLimitBuilder? _limit;
  CategoryLimitBuilder get limit => _$this._limit ??= CategoryLimitBuilder();
  set limit(CategoryLimitBuilder? limit) => _$this._limit = limit;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  CategorySpendingBuilder() {
    CategorySpending._defaults(this);
  }

  CategorySpendingBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _category = $v.category.toBuilder();
      _limit = $v.limit?.toBuilder();
      _totalCents = $v.totalCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CategorySpending other) {
    _$v = other as _$CategorySpending;
  }

  @override
  void update(void Function(CategorySpendingBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CategorySpending build() => _build();

  _$CategorySpending _build() {
    _$CategorySpending _$result;
    try {
      _$result = _$v ??
          _$CategorySpending._(
            category: category.build(),
            limit: _limit?.build(),
            totalCents: BuiltValueNullFieldError.checkNotNull(
                totalCents, r'CategorySpending', 'totalCents'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'category';
        category.build();
        _$failedField = 'limit';
        _limit?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CategorySpending', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
