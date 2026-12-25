// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_expense.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SettlementExpense extends SettlementExpense {
  @override
  final int amountCents;
  @override
  final String categoryName;
  @override
  final Date date;
  @override
  final String description;
  @override
  final String expenseId;
  @override
  final SettlementPerson paidBy;

  factory _$SettlementExpense(
          [void Function(SettlementExpenseBuilder)? updates]) =>
      (SettlementExpenseBuilder()..update(updates))._build();

  _$SettlementExpense._(
      {required this.amountCents,
      required this.categoryName,
      required this.date,
      required this.description,
      required this.expenseId,
      required this.paidBy})
      : super._();
  @override
  SettlementExpense rebuild(void Function(SettlementExpenseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SettlementExpenseBuilder toBuilder() =>
      SettlementExpenseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SettlementExpense &&
        amountCents == other.amountCents &&
        categoryName == other.categoryName &&
        date == other.date &&
        description == other.description &&
        expenseId == other.expenseId &&
        paidBy == other.paidBy;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, categoryName.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, expenseId.hashCode);
    _$hash = $jc(_$hash, paidBy.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SettlementExpense')
          ..add('amountCents', amountCents)
          ..add('categoryName', categoryName)
          ..add('date', date)
          ..add('description', description)
          ..add('expenseId', expenseId)
          ..add('paidBy', paidBy))
        .toString();
  }
}

class SettlementExpenseBuilder
    implements Builder<SettlementExpense, SettlementExpenseBuilder> {
  _$SettlementExpense? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  String? _categoryName;
  String? get categoryName => _$this._categoryName;
  set categoryName(String? categoryName) => _$this._categoryName = categoryName;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _expenseId;
  String? get expenseId => _$this._expenseId;
  set expenseId(String? expenseId) => _$this._expenseId = expenseId;

  SettlementPersonBuilder? _paidBy;
  SettlementPersonBuilder get paidBy =>
      _$this._paidBy ??= SettlementPersonBuilder();
  set paidBy(SettlementPersonBuilder? paidBy) => _$this._paidBy = paidBy;

  SettlementExpenseBuilder() {
    SettlementExpense._defaults(this);
  }

  SettlementExpenseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _categoryName = $v.categoryName;
      _date = $v.date;
      _description = $v.description;
      _expenseId = $v.expenseId;
      _paidBy = $v.paidBy.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SettlementExpense other) {
    _$v = other as _$SettlementExpense;
  }

  @override
  void update(void Function(SettlementExpenseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SettlementExpense build() => _build();

  _$SettlementExpense _build() {
    _$SettlementExpense _$result;
    try {
      _$result = _$v ??
          _$SettlementExpense._(
            amountCents: BuiltValueNullFieldError.checkNotNull(
                amountCents, r'SettlementExpense', 'amountCents'),
            categoryName: BuiltValueNullFieldError.checkNotNull(
                categoryName, r'SettlementExpense', 'categoryName'),
            date: BuiltValueNullFieldError.checkNotNull(
                date, r'SettlementExpense', 'date'),
            description: BuiltValueNullFieldError.checkNotNull(
                description, r'SettlementExpense', 'description'),
            expenseId: BuiltValueNullFieldError.checkNotNull(
                expenseId, r'SettlementExpense', 'expenseId'),
            paidBy: paidBy.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'paidBy';
        paidBy.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SettlementExpense', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
