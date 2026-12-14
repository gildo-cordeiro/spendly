// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'installment.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Installment extends Installment {
  @override
  final int amountCents;
  @override
  final Date dueDate;
  @override
  final int number;
  @override
  final bool paid;

  factory _$Installment([void Function(InstallmentBuilder)? updates]) =>
      (InstallmentBuilder()..update(updates))._build();

  _$Installment._(
      {required this.amountCents,
      required this.dueDate,
      required this.number,
      required this.paid})
      : super._();
  @override
  Installment rebuild(void Function(InstallmentBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InstallmentBuilder toBuilder() => InstallmentBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Installment &&
        amountCents == other.amountCents &&
        dueDate == other.dueDate &&
        number == other.number &&
        paid == other.paid;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, dueDate.hashCode);
    _$hash = $jc(_$hash, number.hashCode);
    _$hash = $jc(_$hash, paid.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Installment')
          ..add('amountCents', amountCents)
          ..add('dueDate', dueDate)
          ..add('number', number)
          ..add('paid', paid))
        .toString();
  }
}

class InstallmentBuilder implements Builder<Installment, InstallmentBuilder> {
  _$Installment? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  Date? _dueDate;
  Date? get dueDate => _$this._dueDate;
  set dueDate(Date? dueDate) => _$this._dueDate = dueDate;

  int? _number;
  int? get number => _$this._number;
  set number(int? number) => _$this._number = number;

  bool? _paid;
  bool? get paid => _$this._paid;
  set paid(bool? paid) => _$this._paid = paid;

  InstallmentBuilder() {
    Installment._defaults(this);
  }

  InstallmentBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _dueDate = $v.dueDate;
      _number = $v.number;
      _paid = $v.paid;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Installment other) {
    _$v = other as _$Installment;
  }

  @override
  void update(void Function(InstallmentBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Installment build() => _build();

  _$Installment _build() {
    final _$result = _$v ??
        _$Installment._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'Installment', 'amountCents'),
          dueDate: BuiltValueNullFieldError.checkNotNull(
              dueDate, r'Installment', 'dueDate'),
          number: BuiltValueNullFieldError.checkNotNull(
              number, r'Installment', 'number'),
          paid: BuiltValueNullFieldError.checkNotNull(
              paid, r'Installment', 'paid'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
