// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'couple_alerts_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CoupleAlertsRequest extends CoupleAlertsRequest {
  @override
  final bool? categoryLimits;
  @override
  final bool enabled;
  @override
  final bool expenses;
  @override
  final bool incomes;
  @override
  final bool invoices;
  @override
  final bool? reserveYield;
  @override
  final bool showAmount;

  factory _$CoupleAlertsRequest(
          [void Function(CoupleAlertsRequestBuilder)? updates]) =>
      (CoupleAlertsRequestBuilder()..update(updates))._build();

  _$CoupleAlertsRequest._(
      {this.categoryLimits,
      required this.enabled,
      required this.expenses,
      required this.incomes,
      required this.invoices,
      this.reserveYield,
      required this.showAmount})
      : super._();
  @override
  CoupleAlertsRequest rebuild(
          void Function(CoupleAlertsRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CoupleAlertsRequestBuilder toBuilder() =>
      CoupleAlertsRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CoupleAlertsRequest &&
        categoryLimits == other.categoryLimits &&
        enabled == other.enabled &&
        expenses == other.expenses &&
        incomes == other.incomes &&
        invoices == other.invoices &&
        reserveYield == other.reserveYield &&
        showAmount == other.showAmount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, categoryLimits.hashCode);
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jc(_$hash, expenses.hashCode);
    _$hash = $jc(_$hash, incomes.hashCode);
    _$hash = $jc(_$hash, invoices.hashCode);
    _$hash = $jc(_$hash, reserveYield.hashCode);
    _$hash = $jc(_$hash, showAmount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CoupleAlertsRequest')
          ..add('categoryLimits', categoryLimits)
          ..add('enabled', enabled)
          ..add('expenses', expenses)
          ..add('incomes', incomes)
          ..add('invoices', invoices)
          ..add('reserveYield', reserveYield)
          ..add('showAmount', showAmount))
        .toString();
  }
}

class CoupleAlertsRequestBuilder
    implements Builder<CoupleAlertsRequest, CoupleAlertsRequestBuilder> {
  _$CoupleAlertsRequest? _$v;

  bool? _categoryLimits;
  bool? get categoryLimits => _$this._categoryLimits;
  set categoryLimits(bool? categoryLimits) =>
      _$this._categoryLimits = categoryLimits;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  bool? _expenses;
  bool? get expenses => _$this._expenses;
  set expenses(bool? expenses) => _$this._expenses = expenses;

  bool? _incomes;
  bool? get incomes => _$this._incomes;
  set incomes(bool? incomes) => _$this._incomes = incomes;

  bool? _invoices;
  bool? get invoices => _$this._invoices;
  set invoices(bool? invoices) => _$this._invoices = invoices;

  bool? _reserveYield;
  bool? get reserveYield => _$this._reserveYield;
  set reserveYield(bool? reserveYield) => _$this._reserveYield = reserveYield;

  bool? _showAmount;
  bool? get showAmount => _$this._showAmount;
  set showAmount(bool? showAmount) => _$this._showAmount = showAmount;

  CoupleAlertsRequestBuilder() {
    CoupleAlertsRequest._defaults(this);
  }

  CoupleAlertsRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _categoryLimits = $v.categoryLimits;
      _enabled = $v.enabled;
      _expenses = $v.expenses;
      _incomes = $v.incomes;
      _invoices = $v.invoices;
      _reserveYield = $v.reserveYield;
      _showAmount = $v.showAmount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CoupleAlertsRequest other) {
    _$v = other as _$CoupleAlertsRequest;
  }

  @override
  void update(void Function(CoupleAlertsRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CoupleAlertsRequest build() => _build();

  _$CoupleAlertsRequest _build() {
    final _$result = _$v ??
        _$CoupleAlertsRequest._(
          categoryLimits: categoryLimits,
          enabled: BuiltValueNullFieldError.checkNotNull(
              enabled, r'CoupleAlertsRequest', 'enabled'),
          expenses: BuiltValueNullFieldError.checkNotNull(
              expenses, r'CoupleAlertsRequest', 'expenses'),
          incomes: BuiltValueNullFieldError.checkNotNull(
              incomes, r'CoupleAlertsRequest', 'incomes'),
          invoices: BuiltValueNullFieldError.checkNotNull(
              invoices, r'CoupleAlertsRequest', 'invoices'),
          reserveYield: reserveYield,
          showAmount: BuiltValueNullFieldError.checkNotNull(
              showAmount, r'CoupleAlertsRequest', 'showAmount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
