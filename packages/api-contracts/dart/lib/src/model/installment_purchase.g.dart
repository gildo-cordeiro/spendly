// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'installment_purchase.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$InstallmentPurchase extends InstallmentPurchase {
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
  final int installmentCount;
  @override
  final int nextNumber;
  @override
  final int paidCount;
  @override
  final int remainingCount;

  factory _$InstallmentPurchase(
          [void Function(InstallmentPurchaseBuilder)? updates]) =>
      (InstallmentPurchaseBuilder()..update(updates))._build();

  _$InstallmentPurchase._(
      {required this.amountCents,
      required this.category,
      required this.description,
      required this.dueDate,
      required this.expenseId,
      required this.installmentCount,
      required this.nextNumber,
      required this.paidCount,
      required this.remainingCount})
      : super._();
  @override
  InstallmentPurchase rebuild(
          void Function(InstallmentPurchaseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InstallmentPurchaseBuilder toBuilder() =>
      InstallmentPurchaseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InstallmentPurchase &&
        amountCents == other.amountCents &&
        category == other.category &&
        description == other.description &&
        dueDate == other.dueDate &&
        expenseId == other.expenseId &&
        installmentCount == other.installmentCount &&
        nextNumber == other.nextNumber &&
        paidCount == other.paidCount &&
        remainingCount == other.remainingCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, dueDate.hashCode);
    _$hash = $jc(_$hash, expenseId.hashCode);
    _$hash = $jc(_$hash, installmentCount.hashCode);
    _$hash = $jc(_$hash, nextNumber.hashCode);
    _$hash = $jc(_$hash, paidCount.hashCode);
    _$hash = $jc(_$hash, remainingCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InstallmentPurchase')
          ..add('amountCents', amountCents)
          ..add('category', category)
          ..add('description', description)
          ..add('dueDate', dueDate)
          ..add('expenseId', expenseId)
          ..add('installmentCount', installmentCount)
          ..add('nextNumber', nextNumber)
          ..add('paidCount', paidCount)
          ..add('remainingCount', remainingCount))
        .toString();
  }
}

class InstallmentPurchaseBuilder
    implements Builder<InstallmentPurchase, InstallmentPurchaseBuilder> {
  _$InstallmentPurchase? _$v;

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

  int? _installmentCount;
  int? get installmentCount => _$this._installmentCount;
  set installmentCount(int? installmentCount) =>
      _$this._installmentCount = installmentCount;

  int? _nextNumber;
  int? get nextNumber => _$this._nextNumber;
  set nextNumber(int? nextNumber) => _$this._nextNumber = nextNumber;

  int? _paidCount;
  int? get paidCount => _$this._paidCount;
  set paidCount(int? paidCount) => _$this._paidCount = paidCount;

  int? _remainingCount;
  int? get remainingCount => _$this._remainingCount;
  set remainingCount(int? remainingCount) =>
      _$this._remainingCount = remainingCount;

  InstallmentPurchaseBuilder() {
    InstallmentPurchase._defaults(this);
  }

  InstallmentPurchaseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _category = $v.category.toBuilder();
      _description = $v.description;
      _dueDate = $v.dueDate;
      _expenseId = $v.expenseId;
      _installmentCount = $v.installmentCount;
      _nextNumber = $v.nextNumber;
      _paidCount = $v.paidCount;
      _remainingCount = $v.remainingCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InstallmentPurchase other) {
    _$v = other as _$InstallmentPurchase;
  }

  @override
  void update(void Function(InstallmentPurchaseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InstallmentPurchase build() => _build();

  _$InstallmentPurchase _build() {
    _$InstallmentPurchase _$result;
    try {
      _$result = _$v ??
          _$InstallmentPurchase._(
            amountCents: BuiltValueNullFieldError.checkNotNull(
                amountCents, r'InstallmentPurchase', 'amountCents'),
            category: category.build(),
            description: BuiltValueNullFieldError.checkNotNull(
                description, r'InstallmentPurchase', 'description'),
            dueDate: BuiltValueNullFieldError.checkNotNull(
                dueDate, r'InstallmentPurchase', 'dueDate'),
            expenseId: BuiltValueNullFieldError.checkNotNull(
                expenseId, r'InstallmentPurchase', 'expenseId'),
            installmentCount: BuiltValueNullFieldError.checkNotNull(
                installmentCount, r'InstallmentPurchase', 'installmentCount'),
            nextNumber: BuiltValueNullFieldError.checkNotNull(
                nextNumber, r'InstallmentPurchase', 'nextNumber'),
            paidCount: BuiltValueNullFieldError.checkNotNull(
                paidCount, r'InstallmentPurchase', 'paidCount'),
            remainingCount: BuiltValueNullFieldError.checkNotNull(
                remainingCount, r'InstallmentPurchase', 'remainingCount'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'category';
        category.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'InstallmentPurchase', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
