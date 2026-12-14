// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monthly_expense.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MonthlyExpense extends MonthlyExpense {
  @override
  final Expense expense;
  @override
  final Installment installment;

  factory _$MonthlyExpense([void Function(MonthlyExpenseBuilder)? updates]) =>
      (MonthlyExpenseBuilder()..update(updates))._build();

  _$MonthlyExpense._({required this.expense, required this.installment})
      : super._();
  @override
  MonthlyExpense rebuild(void Function(MonthlyExpenseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MonthlyExpenseBuilder toBuilder() => MonthlyExpenseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MonthlyExpense &&
        expense == other.expense &&
        installment == other.installment;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, expense.hashCode);
    _$hash = $jc(_$hash, installment.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MonthlyExpense')
          ..add('expense', expense)
          ..add('installment', installment))
        .toString();
  }
}

class MonthlyExpenseBuilder
    implements Builder<MonthlyExpense, MonthlyExpenseBuilder> {
  _$MonthlyExpense? _$v;

  ExpenseBuilder? _expense;
  ExpenseBuilder get expense => _$this._expense ??= ExpenseBuilder();
  set expense(ExpenseBuilder? expense) => _$this._expense = expense;

  InstallmentBuilder? _installment;
  InstallmentBuilder get installment =>
      _$this._installment ??= InstallmentBuilder();
  set installment(InstallmentBuilder? installment) =>
      _$this._installment = installment;

  MonthlyExpenseBuilder() {
    MonthlyExpense._defaults(this);
  }

  MonthlyExpenseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _expense = $v.expense.toBuilder();
      _installment = $v.installment.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MonthlyExpense other) {
    _$v = other as _$MonthlyExpense;
  }

  @override
  void update(void Function(MonthlyExpenseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MonthlyExpense build() => _build();

  _$MonthlyExpense _build() {
    _$MonthlyExpense _$result;
    try {
      _$result = _$v ??
          _$MonthlyExpense._(
            expense: expense.build(),
            installment: installment.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'expense';
        expense.build();
        _$failedField = 'installment';
        installment.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MonthlyExpense', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
