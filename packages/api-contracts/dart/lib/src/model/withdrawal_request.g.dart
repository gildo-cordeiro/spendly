// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'withdrawal_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$WithdrawalRequest extends WithdrawalRequest {
  @override
  final int amountCents;
  @override
  final Date date;
  @override
  final String? note;

  factory _$WithdrawalRequest(
          [void Function(WithdrawalRequestBuilder)? updates]) =>
      (WithdrawalRequestBuilder()..update(updates))._build();

  _$WithdrawalRequest._(
      {required this.amountCents, required this.date, this.note})
      : super._();
  @override
  WithdrawalRequest rebuild(void Function(WithdrawalRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WithdrawalRequestBuilder toBuilder() =>
      WithdrawalRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WithdrawalRequest &&
        amountCents == other.amountCents &&
        date == other.date &&
        note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WithdrawalRequest')
          ..add('amountCents', amountCents)
          ..add('date', date)
          ..add('note', note))
        .toString();
  }
}

class WithdrawalRequestBuilder
    implements Builder<WithdrawalRequest, WithdrawalRequestBuilder> {
  _$WithdrawalRequest? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  WithdrawalRequestBuilder() {
    WithdrawalRequest._defaults(this);
  }

  WithdrawalRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _date = $v.date;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WithdrawalRequest other) {
    _$v = other as _$WithdrawalRequest;
  }

  @override
  void update(void Function(WithdrawalRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WithdrawalRequest build() => _build();

  _$WithdrawalRequest _build() {
    final _$result = _$v ??
        _$WithdrawalRequest._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'WithdrawalRequest', 'amountCents'),
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'WithdrawalRequest', 'date'),
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
