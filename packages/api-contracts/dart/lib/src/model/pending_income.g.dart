// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_income.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PendingIncome extends PendingIncome {
  @override
  final int amountCents;
  @override
  final Date date;
  @override
  final String description;
  @override
  final String id;

  factory _$PendingIncome([void Function(PendingIncomeBuilder)? updates]) =>
      (PendingIncomeBuilder()..update(updates))._build();

  _$PendingIncome._(
      {required this.amountCents,
      required this.date,
      required this.description,
      required this.id})
      : super._();
  @override
  PendingIncome rebuild(void Function(PendingIncomeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PendingIncomeBuilder toBuilder() => PendingIncomeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PendingIncome &&
        amountCents == other.amountCents &&
        date == other.date &&
        description == other.description &&
        id == other.id;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PendingIncome')
          ..add('amountCents', amountCents)
          ..add('date', date)
          ..add('description', description)
          ..add('id', id))
        .toString();
  }
}

class PendingIncomeBuilder
    implements Builder<PendingIncome, PendingIncomeBuilder> {
  _$PendingIncome? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  PendingIncomeBuilder() {
    PendingIncome._defaults(this);
  }

  PendingIncomeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _date = $v.date;
      _description = $v.description;
      _id = $v.id;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PendingIncome other) {
    _$v = other as _$PendingIncome;
  }

  @override
  void update(void Function(PendingIncomeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PendingIncome build() => _build();

  _$PendingIncome _build() {
    final _$result = _$v ??
        _$PendingIncome._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'PendingIncome', 'amountCents'),
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'PendingIncome', 'date'),
          description: BuiltValueNullFieldError.checkNotNull(
              description, r'PendingIncome', 'description'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'PendingIncome', 'id'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
