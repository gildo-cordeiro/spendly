// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Income extends Income {
  @override
  final int amountCents;
  @override
  final String? categoryId;
  @override
  final DateTime createdAt;
  @override
  final Date date;
  @override
  final String description;
  @override
  final String id;
  @override
  final bool recurring;
  @override
  final String? recurringUntil;
  @override
  final String referenceMonth;

  factory _$Income([void Function(IncomeBuilder)? updates]) =>
      (IncomeBuilder()..update(updates))._build();

  _$Income._(
      {required this.amountCents,
      this.categoryId,
      required this.createdAt,
      required this.date,
      required this.description,
      required this.id,
      required this.recurring,
      this.recurringUntil,
      required this.referenceMonth})
      : super._();
  @override
  Income rebuild(void Function(IncomeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IncomeBuilder toBuilder() => IncomeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Income &&
        amountCents == other.amountCents &&
        categoryId == other.categoryId &&
        createdAt == other.createdAt &&
        date == other.date &&
        description == other.description &&
        id == other.id &&
        recurring == other.recurring &&
        recurringUntil == other.recurringUntil &&
        referenceMonth == other.referenceMonth;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, categoryId.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, recurring.hashCode);
    _$hash = $jc(_$hash, recurringUntil.hashCode);
    _$hash = $jc(_$hash, referenceMonth.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Income')
          ..add('amountCents', amountCents)
          ..add('categoryId', categoryId)
          ..add('createdAt', createdAt)
          ..add('date', date)
          ..add('description', description)
          ..add('id', id)
          ..add('recurring', recurring)
          ..add('recurringUntil', recurringUntil)
          ..add('referenceMonth', referenceMonth))
        .toString();
  }
}

class IncomeBuilder implements Builder<Income, IncomeBuilder> {
  _$Income? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  String? _categoryId;
  String? get categoryId => _$this._categoryId;
  set categoryId(String? categoryId) => _$this._categoryId = categoryId;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  bool? _recurring;
  bool? get recurring => _$this._recurring;
  set recurring(bool? recurring) => _$this._recurring = recurring;

  String? _recurringUntil;
  String? get recurringUntil => _$this._recurringUntil;
  set recurringUntil(String? recurringUntil) =>
      _$this._recurringUntil = recurringUntil;

  String? _referenceMonth;
  String? get referenceMonth => _$this._referenceMonth;
  set referenceMonth(String? referenceMonth) =>
      _$this._referenceMonth = referenceMonth;

  IncomeBuilder() {
    Income._defaults(this);
  }

  IncomeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _categoryId = $v.categoryId;
      _createdAt = $v.createdAt;
      _date = $v.date;
      _description = $v.description;
      _id = $v.id;
      _recurring = $v.recurring;
      _recurringUntil = $v.recurringUntil;
      _referenceMonth = $v.referenceMonth;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Income other) {
    _$v = other as _$Income;
  }

  @override
  void update(void Function(IncomeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Income build() => _build();

  _$Income _build() {
    final _$result = _$v ??
        _$Income._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'Income', 'amountCents'),
          categoryId: categoryId,
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'Income', 'createdAt'),
          date: BuiltValueNullFieldError.checkNotNull(date, r'Income', 'date'),
          description: BuiltValueNullFieldError.checkNotNull(
              description, r'Income', 'description'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'Income', 'id'),
          recurring: BuiltValueNullFieldError.checkNotNull(
              recurring, r'Income', 'recurring'),
          recurringUntil: recurringUntil,
          referenceMonth: BuiltValueNullFieldError.checkNotNull(
              referenceMonth, r'Income', 'referenceMonth'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
