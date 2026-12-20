// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'month_distribution.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MonthDistribution extends MonthDistribution {
  @override
  final BuiltList<CategoryShare> byCategory;
  @override
  final BuiltList<PaymentMethodShare> byPaymentMethod;
  @override
  final String month;
  @override
  final int totalCents;

  factory _$MonthDistribution(
          [void Function(MonthDistributionBuilder)? updates]) =>
      (MonthDistributionBuilder()..update(updates))._build();

  _$MonthDistribution._(
      {required this.byCategory,
      required this.byPaymentMethod,
      required this.month,
      required this.totalCents})
      : super._();
  @override
  MonthDistribution rebuild(void Function(MonthDistributionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MonthDistributionBuilder toBuilder() =>
      MonthDistributionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MonthDistribution &&
        byCategory == other.byCategory &&
        byPaymentMethod == other.byPaymentMethod &&
        month == other.month &&
        totalCents == other.totalCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, byCategory.hashCode);
    _$hash = $jc(_$hash, byPaymentMethod.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MonthDistribution')
          ..add('byCategory', byCategory)
          ..add('byPaymentMethod', byPaymentMethod)
          ..add('month', month)
          ..add('totalCents', totalCents))
        .toString();
  }
}

class MonthDistributionBuilder
    implements Builder<MonthDistribution, MonthDistributionBuilder> {
  _$MonthDistribution? _$v;

  ListBuilder<CategoryShare>? _byCategory;
  ListBuilder<CategoryShare> get byCategory =>
      _$this._byCategory ??= ListBuilder<CategoryShare>();
  set byCategory(ListBuilder<CategoryShare>? byCategory) =>
      _$this._byCategory = byCategory;

  ListBuilder<PaymentMethodShare>? _byPaymentMethod;
  ListBuilder<PaymentMethodShare> get byPaymentMethod =>
      _$this._byPaymentMethod ??= ListBuilder<PaymentMethodShare>();
  set byPaymentMethod(ListBuilder<PaymentMethodShare>? byPaymentMethod) =>
      _$this._byPaymentMethod = byPaymentMethod;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  MonthDistributionBuilder() {
    MonthDistribution._defaults(this);
  }

  MonthDistributionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _byCategory = $v.byCategory.toBuilder();
      _byPaymentMethod = $v.byPaymentMethod.toBuilder();
      _month = $v.month;
      _totalCents = $v.totalCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MonthDistribution other) {
    _$v = other as _$MonthDistribution;
  }

  @override
  void update(void Function(MonthDistributionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MonthDistribution build() => _build();

  _$MonthDistribution _build() {
    _$MonthDistribution _$result;
    try {
      _$result = _$v ??
          _$MonthDistribution._(
            byCategory: byCategory.build(),
            byPaymentMethod: byPaymentMethod.build(),
            month: BuiltValueNullFieldError.checkNotNull(
                month, r'MonthDistribution', 'month'),
            totalCents: BuiltValueNullFieldError.checkNotNull(
                totalCents, r'MonthDistribution', 'totalCents'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'byCategory';
        byCategory.build();
        _$failedField = 'byPaymentMethod';
        byPaymentMethod.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MonthDistribution', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
