// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_expense.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RecurringExpense extends RecurringExpense {
  @override
  final bool active;
  @override
  final int amountCents;
  @override
  final Category category;
  @override
  final DateTime createdAt;
  @override
  final int dayOfMonth;
  @override
  final String description;
  @override
  final String id;

  factory _$RecurringExpense(
          [void Function(RecurringExpenseBuilder)? updates]) =>
      (RecurringExpenseBuilder()..update(updates))._build();

  _$RecurringExpense._(
      {required this.active,
      required this.amountCents,
      required this.category,
      required this.createdAt,
      required this.dayOfMonth,
      required this.description,
      required this.id})
      : super._();
  @override
  RecurringExpense rebuild(void Function(RecurringExpenseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecurringExpenseBuilder toBuilder() =>
      RecurringExpenseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecurringExpense &&
        active == other.active &&
        amountCents == other.amountCents &&
        category == other.category &&
        createdAt == other.createdAt &&
        dayOfMonth == other.dayOfMonth &&
        description == other.description &&
        id == other.id;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, active.hashCode);
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, dayOfMonth.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecurringExpense')
          ..add('active', active)
          ..add('amountCents', amountCents)
          ..add('category', category)
          ..add('createdAt', createdAt)
          ..add('dayOfMonth', dayOfMonth)
          ..add('description', description)
          ..add('id', id))
        .toString();
  }
}

class RecurringExpenseBuilder
    implements Builder<RecurringExpense, RecurringExpenseBuilder> {
  _$RecurringExpense? _$v;

  bool? _active;
  bool? get active => _$this._active;
  set active(bool? active) => _$this._active = active;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  CategoryBuilder? _category;
  CategoryBuilder get category => _$this._category ??= CategoryBuilder();
  set category(CategoryBuilder? category) => _$this._category = category;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  int? _dayOfMonth;
  int? get dayOfMonth => _$this._dayOfMonth;
  set dayOfMonth(int? dayOfMonth) => _$this._dayOfMonth = dayOfMonth;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  RecurringExpenseBuilder() {
    RecurringExpense._defaults(this);
  }

  RecurringExpenseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _active = $v.active;
      _amountCents = $v.amountCents;
      _category = $v.category.toBuilder();
      _createdAt = $v.createdAt;
      _dayOfMonth = $v.dayOfMonth;
      _description = $v.description;
      _id = $v.id;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecurringExpense other) {
    _$v = other as _$RecurringExpense;
  }

  @override
  void update(void Function(RecurringExpenseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecurringExpense build() => _build();

  _$RecurringExpense _build() {
    _$RecurringExpense _$result;
    try {
      _$result = _$v ??
          _$RecurringExpense._(
            active: BuiltValueNullFieldError.checkNotNull(
                active, r'RecurringExpense', 'active'),
            amountCents: BuiltValueNullFieldError.checkNotNull(
                amountCents, r'RecurringExpense', 'amountCents'),
            category: category.build(),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'RecurringExpense', 'createdAt'),
            dayOfMonth: BuiltValueNullFieldError.checkNotNull(
                dayOfMonth, r'RecurringExpense', 'dayOfMonth'),
            description: BuiltValueNullFieldError.checkNotNull(
                description, r'RecurringExpense', 'description'),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'RecurringExpense', 'id'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'category';
        category.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RecurringExpense', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
