// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_comparison.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CategoryComparison extends CategoryComparison {
  @override
  final CategoryChange? biggestDecrease;
  @override
  final CategoryChange? biggestIncrease;
  @override
  final int? changeBasisPoints;
  @override
  final int differenceCents;
  @override
  final BuiltList<CategoryChange> items;
  @override
  final String month;
  @override
  final String previousMonth;
  @override
  final int previousTotalCents;
  @override
  final int totalCents;

  factory _$CategoryComparison(
          [void Function(CategoryComparisonBuilder)? updates]) =>
      (CategoryComparisonBuilder()..update(updates))._build();

  _$CategoryComparison._(
      {this.biggestDecrease,
      this.biggestIncrease,
      this.changeBasisPoints,
      required this.differenceCents,
      required this.items,
      required this.month,
      required this.previousMonth,
      required this.previousTotalCents,
      required this.totalCents})
      : super._();
  @override
  CategoryComparison rebuild(
          void Function(CategoryComparisonBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CategoryComparisonBuilder toBuilder() =>
      CategoryComparisonBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CategoryComparison &&
        biggestDecrease == other.biggestDecrease &&
        biggestIncrease == other.biggestIncrease &&
        changeBasisPoints == other.changeBasisPoints &&
        differenceCents == other.differenceCents &&
        items == other.items &&
        month == other.month &&
        previousMonth == other.previousMonth &&
        previousTotalCents == other.previousTotalCents &&
        totalCents == other.totalCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, biggestDecrease.hashCode);
    _$hash = $jc(_$hash, biggestIncrease.hashCode);
    _$hash = $jc(_$hash, changeBasisPoints.hashCode);
    _$hash = $jc(_$hash, differenceCents.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, previousMonth.hashCode);
    _$hash = $jc(_$hash, previousTotalCents.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CategoryComparison')
          ..add('biggestDecrease', biggestDecrease)
          ..add('biggestIncrease', biggestIncrease)
          ..add('changeBasisPoints', changeBasisPoints)
          ..add('differenceCents', differenceCents)
          ..add('items', items)
          ..add('month', month)
          ..add('previousMonth', previousMonth)
          ..add('previousTotalCents', previousTotalCents)
          ..add('totalCents', totalCents))
        .toString();
  }
}

class CategoryComparisonBuilder
    implements Builder<CategoryComparison, CategoryComparisonBuilder> {
  _$CategoryComparison? _$v;

  CategoryChangeBuilder? _biggestDecrease;
  CategoryChangeBuilder get biggestDecrease =>
      _$this._biggestDecrease ??= CategoryChangeBuilder();
  set biggestDecrease(CategoryChangeBuilder? biggestDecrease) =>
      _$this._biggestDecrease = biggestDecrease;

  CategoryChangeBuilder? _biggestIncrease;
  CategoryChangeBuilder get biggestIncrease =>
      _$this._biggestIncrease ??= CategoryChangeBuilder();
  set biggestIncrease(CategoryChangeBuilder? biggestIncrease) =>
      _$this._biggestIncrease = biggestIncrease;

  int? _changeBasisPoints;
  int? get changeBasisPoints => _$this._changeBasisPoints;
  set changeBasisPoints(int? changeBasisPoints) =>
      _$this._changeBasisPoints = changeBasisPoints;

  int? _differenceCents;
  int? get differenceCents => _$this._differenceCents;
  set differenceCents(int? differenceCents) =>
      _$this._differenceCents = differenceCents;

  ListBuilder<CategoryChange>? _items;
  ListBuilder<CategoryChange> get items =>
      _$this._items ??= ListBuilder<CategoryChange>();
  set items(ListBuilder<CategoryChange>? items) => _$this._items = items;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  String? _previousMonth;
  String? get previousMonth => _$this._previousMonth;
  set previousMonth(String? previousMonth) =>
      _$this._previousMonth = previousMonth;

  int? _previousTotalCents;
  int? get previousTotalCents => _$this._previousTotalCents;
  set previousTotalCents(int? previousTotalCents) =>
      _$this._previousTotalCents = previousTotalCents;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  CategoryComparisonBuilder() {
    CategoryComparison._defaults(this);
  }

  CategoryComparisonBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _biggestDecrease = $v.biggestDecrease?.toBuilder();
      _biggestIncrease = $v.biggestIncrease?.toBuilder();
      _changeBasisPoints = $v.changeBasisPoints;
      _differenceCents = $v.differenceCents;
      _items = $v.items.toBuilder();
      _month = $v.month;
      _previousMonth = $v.previousMonth;
      _previousTotalCents = $v.previousTotalCents;
      _totalCents = $v.totalCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CategoryComparison other) {
    _$v = other as _$CategoryComparison;
  }

  @override
  void update(void Function(CategoryComparisonBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CategoryComparison build() => _build();

  _$CategoryComparison _build() {
    _$CategoryComparison _$result;
    try {
      _$result = _$v ??
          _$CategoryComparison._(
            biggestDecrease: _biggestDecrease?.build(),
            biggestIncrease: _biggestIncrease?.build(),
            changeBasisPoints: changeBasisPoints,
            differenceCents: BuiltValueNullFieldError.checkNotNull(
                differenceCents, r'CategoryComparison', 'differenceCents'),
            items: items.build(),
            month: BuiltValueNullFieldError.checkNotNull(
                month, r'CategoryComparison', 'month'),
            previousMonth: BuiltValueNullFieldError.checkNotNull(
                previousMonth, r'CategoryComparison', 'previousMonth'),
            previousTotalCents: BuiltValueNullFieldError.checkNotNull(
                previousTotalCents,
                r'CategoryComparison',
                'previousTotalCents'),
            totalCents: BuiltValueNullFieldError.checkNotNull(
                totalCents, r'CategoryComparison', 'totalCents'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'biggestDecrease';
        _biggestDecrease?.build();
        _$failedField = 'biggestIncrease';
        _biggestIncrease?.build();

        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CategoryComparison', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
