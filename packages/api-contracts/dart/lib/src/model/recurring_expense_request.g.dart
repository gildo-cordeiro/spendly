// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_expense_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RecurringExpenseRequest extends RecurringExpenseRequest {
  @override
  final int amountCents;
  @override
  final String categoryId;
  @override
  final int dayOfMonth;
  @override
  final String description;

  factory _$RecurringExpenseRequest(
          [void Function(RecurringExpenseRequestBuilder)? updates]) =>
      (RecurringExpenseRequestBuilder()..update(updates))._build();

  _$RecurringExpenseRequest._(
      {required this.amountCents,
      required this.categoryId,
      required this.dayOfMonth,
      required this.description})
      : super._();
  @override
  RecurringExpenseRequest rebuild(
          void Function(RecurringExpenseRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecurringExpenseRequestBuilder toBuilder() =>
      RecurringExpenseRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecurringExpenseRequest &&
        amountCents == other.amountCents &&
        categoryId == other.categoryId &&
        dayOfMonth == other.dayOfMonth &&
        description == other.description;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, categoryId.hashCode);
    _$hash = $jc(_$hash, dayOfMonth.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecurringExpenseRequest')
          ..add('amountCents', amountCents)
          ..add('categoryId', categoryId)
          ..add('dayOfMonth', dayOfMonth)
          ..add('description', description))
        .toString();
  }
}

class RecurringExpenseRequestBuilder
    implements
        Builder<RecurringExpenseRequest, RecurringExpenseRequestBuilder> {
  _$RecurringExpenseRequest? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  String? _categoryId;
  String? get categoryId => _$this._categoryId;
  set categoryId(String? categoryId) => _$this._categoryId = categoryId;

  int? _dayOfMonth;
  int? get dayOfMonth => _$this._dayOfMonth;
  set dayOfMonth(int? dayOfMonth) => _$this._dayOfMonth = dayOfMonth;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  RecurringExpenseRequestBuilder() {
    RecurringExpenseRequest._defaults(this);
  }

  RecurringExpenseRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _categoryId = $v.categoryId;
      _dayOfMonth = $v.dayOfMonth;
      _description = $v.description;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecurringExpenseRequest other) {
    _$v = other as _$RecurringExpenseRequest;
  }

  @override
  void update(void Function(RecurringExpenseRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecurringExpenseRequest build() => _build();

  _$RecurringExpenseRequest _build() {
    final _$result = _$v ??
        _$RecurringExpenseRequest._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'RecurringExpenseRequest', 'amountCents'),
          categoryId: BuiltValueNullFieldError.checkNotNull(
              categoryId, r'RecurringExpenseRequest', 'categoryId'),
          dayOfMonth: BuiltValueNullFieldError.checkNotNull(
              dayOfMonth, r'RecurringExpenseRequest', 'dayOfMonth'),
          description: BuiltValueNullFieldError.checkNotNull(
              description, r'RecurringExpenseRequest', 'description'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
