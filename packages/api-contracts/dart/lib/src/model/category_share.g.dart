// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_share.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CategoryShare extends CategoryShare {
  @override
  final Category category;
  @override
  final int shareBasisPoints;
  @override
  final int totalCents;

  factory _$CategoryShare([void Function(CategoryShareBuilder)? updates]) =>
      (CategoryShareBuilder()..update(updates))._build();

  _$CategoryShare._(
      {required this.category,
      required this.shareBasisPoints,
      required this.totalCents})
      : super._();
  @override
  CategoryShare rebuild(void Function(CategoryShareBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CategoryShareBuilder toBuilder() => CategoryShareBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CategoryShare &&
        category == other.category &&
        shareBasisPoints == other.shareBasisPoints &&
        totalCents == other.totalCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, shareBasisPoints.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CategoryShare')
          ..add('category', category)
          ..add('shareBasisPoints', shareBasisPoints)
          ..add('totalCents', totalCents))
        .toString();
  }
}

class CategoryShareBuilder
    implements Builder<CategoryShare, CategoryShareBuilder> {
  _$CategoryShare? _$v;

  CategoryBuilder? _category;
  CategoryBuilder get category => _$this._category ??= CategoryBuilder();
  set category(CategoryBuilder? category) => _$this._category = category;

  int? _shareBasisPoints;
  int? get shareBasisPoints => _$this._shareBasisPoints;
  set shareBasisPoints(int? shareBasisPoints) =>
      _$this._shareBasisPoints = shareBasisPoints;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  CategoryShareBuilder() {
    CategoryShare._defaults(this);
  }

  CategoryShareBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _category = $v.category.toBuilder();
      _shareBasisPoints = $v.shareBasisPoints;
      _totalCents = $v.totalCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CategoryShare other) {
    _$v = other as _$CategoryShare;
  }

  @override
  void update(void Function(CategoryShareBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CategoryShare build() => _build();

  _$CategoryShare _build() {
    _$CategoryShare _$result;
    try {
      _$result = _$v ??
          _$CategoryShare._(
            category: category.build(),
            shareBasisPoints: BuiltValueNullFieldError.checkNotNull(
                shareBasisPoints, r'CategoryShare', 'shareBasisPoints'),
            totalCents: BuiltValueNullFieldError.checkNotNull(
                totalCents, r'CategoryShare', 'totalCents'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'category';
        category.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CategoryShare', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
