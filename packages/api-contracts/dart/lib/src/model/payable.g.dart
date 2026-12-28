// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payable.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Payable extends Payable {
  @override
  final int amountCents;
  @override
  final String description;
  @override
  final Date dueDate;
  @override
  final String expenseId;

  factory _$Payable([void Function(PayableBuilder)? updates]) =>
      (PayableBuilder()..update(updates))._build();

  _$Payable._(
      {required this.amountCents,
      required this.description,
      required this.dueDate,
      required this.expenseId})
      : super._();
  @override
  Payable rebuild(void Function(PayableBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PayableBuilder toBuilder() => PayableBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Payable &&
        amountCents == other.amountCents &&
        description == other.description &&
        dueDate == other.dueDate &&
        expenseId == other.expenseId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, dueDate.hashCode);
    _$hash = $jc(_$hash, expenseId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Payable')
          ..add('amountCents', amountCents)
          ..add('description', description)
          ..add('dueDate', dueDate)
          ..add('expenseId', expenseId))
        .toString();
  }
}

class PayableBuilder implements Builder<Payable, PayableBuilder> {
  _$Payable? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  Date? _dueDate;
  Date? get dueDate => _$this._dueDate;
  set dueDate(Date? dueDate) => _$this._dueDate = dueDate;

  String? _expenseId;
  String? get expenseId => _$this._expenseId;
  set expenseId(String? expenseId) => _$this._expenseId = expenseId;

  PayableBuilder() {
    Payable._defaults(this);
  }

  PayableBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _description = $v.description;
      _dueDate = $v.dueDate;
      _expenseId = $v.expenseId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Payable other) {
    _$v = other as _$Payable;
  }

  @override
  void update(void Function(PayableBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Payable build() => _build();

  _$Payable _build() {
    final _$result = _$v ??
        _$Payable._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'Payable', 'amountCents'),
          description: BuiltValueNullFieldError.checkNotNull(
              description, r'Payable', 'description'),
          dueDate: BuiltValueNullFieldError.checkNotNull(
              dueDate, r'Payable', 'dueDate'),
          expenseId: BuiltValueNullFieldError.checkNotNull(
              expenseId, r'Payable', 'expenseId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
