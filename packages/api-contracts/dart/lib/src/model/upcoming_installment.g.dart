// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upcoming_installment.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UpcomingInstallment extends UpcomingInstallment {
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
  final int number;

  factory _$UpcomingInstallment(
          [void Function(UpcomingInstallmentBuilder)? updates]) =>
      (UpcomingInstallmentBuilder()..update(updates))._build();

  _$UpcomingInstallment._(
      {required this.amountCents,
      required this.category,
      required this.description,
      required this.dueDate,
      required this.expenseId,
      required this.installmentCount,
      required this.number})
      : super._();
  @override
  UpcomingInstallment rebuild(
          void Function(UpcomingInstallmentBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UpcomingInstallmentBuilder toBuilder() =>
      UpcomingInstallmentBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UpcomingInstallment &&
        amountCents == other.amountCents &&
        category == other.category &&
        description == other.description &&
        dueDate == other.dueDate &&
        expenseId == other.expenseId &&
        installmentCount == other.installmentCount &&
        number == other.number;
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
    _$hash = $jc(_$hash, number.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UpcomingInstallment')
          ..add('amountCents', amountCents)
          ..add('category', category)
          ..add('description', description)
          ..add('dueDate', dueDate)
          ..add('expenseId', expenseId)
          ..add('installmentCount', installmentCount)
          ..add('number', number))
        .toString();
  }
}

class UpcomingInstallmentBuilder
    implements Builder<UpcomingInstallment, UpcomingInstallmentBuilder> {
  _$UpcomingInstallment? _$v;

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

  int? _number;
  int? get number => _$this._number;
  set number(int? number) => _$this._number = number;

  UpcomingInstallmentBuilder() {
    UpcomingInstallment._defaults(this);
  }

  UpcomingInstallmentBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _category = $v.category.toBuilder();
      _description = $v.description;
      _dueDate = $v.dueDate;
      _expenseId = $v.expenseId;
      _installmentCount = $v.installmentCount;
      _number = $v.number;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UpcomingInstallment other) {
    _$v = other as _$UpcomingInstallment;
  }

  @override
  void update(void Function(UpcomingInstallmentBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UpcomingInstallment build() => _build();

  _$UpcomingInstallment _build() {
    _$UpcomingInstallment _$result;
    try {
      _$result = _$v ??
          _$UpcomingInstallment._(
            amountCents: BuiltValueNullFieldError.checkNotNull(
                amountCents, r'UpcomingInstallment', 'amountCents'),
            category: category.build(),
            description: BuiltValueNullFieldError.checkNotNull(
                description, r'UpcomingInstallment', 'description'),
            dueDate: BuiltValueNullFieldError.checkNotNull(
                dueDate, r'UpcomingInstallment', 'dueDate'),
            expenseId: BuiltValueNullFieldError.checkNotNull(
                expenseId, r'UpcomingInstallment', 'expenseId'),
            installmentCount: BuiltValueNullFieldError.checkNotNull(
                installmentCount, r'UpcomingInstallment', 'installmentCount'),
            number: BuiltValueNullFieldError.checkNotNull(
                number, r'UpcomingInstallment', 'number'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'category';
        category.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'UpcomingInstallment', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
