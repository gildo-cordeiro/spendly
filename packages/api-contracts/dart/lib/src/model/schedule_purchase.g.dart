// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_purchase.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SchedulePurchase extends SchedulePurchase {
  @override
  final String? cardId;
  @override
  final Category category;
  @override
  final String description;
  @override
  final String expenseId;
  @override
  final int installmentCents;
  @override
  final int installmentCount;
  @override
  final Date lastDueDate;
  @override
  final Date nextDueDate;
  @override
  final int nextNumber;
  @override
  final int paidCount;
  @override
  final int remainingCents;

  factory _$SchedulePurchase(
          [void Function(SchedulePurchaseBuilder)? updates]) =>
      (SchedulePurchaseBuilder()..update(updates))._build();

  _$SchedulePurchase._(
      {this.cardId,
      required this.category,
      required this.description,
      required this.expenseId,
      required this.installmentCents,
      required this.installmentCount,
      required this.lastDueDate,
      required this.nextDueDate,
      required this.nextNumber,
      required this.paidCount,
      required this.remainingCents})
      : super._();
  @override
  SchedulePurchase rebuild(void Function(SchedulePurchaseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SchedulePurchaseBuilder toBuilder() =>
      SchedulePurchaseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SchedulePurchase &&
        cardId == other.cardId &&
        category == other.category &&
        description == other.description &&
        expenseId == other.expenseId &&
        installmentCents == other.installmentCents &&
        installmentCount == other.installmentCount &&
        lastDueDate == other.lastDueDate &&
        nextDueDate == other.nextDueDate &&
        nextNumber == other.nextNumber &&
        paidCount == other.paidCount &&
        remainingCents == other.remainingCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, cardId.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, expenseId.hashCode);
    _$hash = $jc(_$hash, installmentCents.hashCode);
    _$hash = $jc(_$hash, installmentCount.hashCode);
    _$hash = $jc(_$hash, lastDueDate.hashCode);
    _$hash = $jc(_$hash, nextDueDate.hashCode);
    _$hash = $jc(_$hash, nextNumber.hashCode);
    _$hash = $jc(_$hash, paidCount.hashCode);
    _$hash = $jc(_$hash, remainingCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SchedulePurchase')
          ..add('cardId', cardId)
          ..add('category', category)
          ..add('description', description)
          ..add('expenseId', expenseId)
          ..add('installmentCents', installmentCents)
          ..add('installmentCount', installmentCount)
          ..add('lastDueDate', lastDueDate)
          ..add('nextDueDate', nextDueDate)
          ..add('nextNumber', nextNumber)
          ..add('paidCount', paidCount)
          ..add('remainingCents', remainingCents))
        .toString();
  }
}

class SchedulePurchaseBuilder
    implements Builder<SchedulePurchase, SchedulePurchaseBuilder> {
  _$SchedulePurchase? _$v;

  String? _cardId;
  String? get cardId => _$this._cardId;
  set cardId(String? cardId) => _$this._cardId = cardId;

  CategoryBuilder? _category;
  CategoryBuilder get category => _$this._category ??= CategoryBuilder();
  set category(CategoryBuilder? category) => _$this._category = category;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _expenseId;
  String? get expenseId => _$this._expenseId;
  set expenseId(String? expenseId) => _$this._expenseId = expenseId;

  int? _installmentCents;
  int? get installmentCents => _$this._installmentCents;
  set installmentCents(int? installmentCents) =>
      _$this._installmentCents = installmentCents;

  int? _installmentCount;
  int? get installmentCount => _$this._installmentCount;
  set installmentCount(int? installmentCount) =>
      _$this._installmentCount = installmentCount;

  Date? _lastDueDate;
  Date? get lastDueDate => _$this._lastDueDate;
  set lastDueDate(Date? lastDueDate) => _$this._lastDueDate = lastDueDate;

  Date? _nextDueDate;
  Date? get nextDueDate => _$this._nextDueDate;
  set nextDueDate(Date? nextDueDate) => _$this._nextDueDate = nextDueDate;

  int? _nextNumber;
  int? get nextNumber => _$this._nextNumber;
  set nextNumber(int? nextNumber) => _$this._nextNumber = nextNumber;

  int? _paidCount;
  int? get paidCount => _$this._paidCount;
  set paidCount(int? paidCount) => _$this._paidCount = paidCount;

  int? _remainingCents;
  int? get remainingCents => _$this._remainingCents;
  set remainingCents(int? remainingCents) =>
      _$this._remainingCents = remainingCents;

  SchedulePurchaseBuilder() {
    SchedulePurchase._defaults(this);
  }

  SchedulePurchaseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _cardId = $v.cardId;
      _category = $v.category.toBuilder();
      _description = $v.description;
      _expenseId = $v.expenseId;
      _installmentCents = $v.installmentCents;
      _installmentCount = $v.installmentCount;
      _lastDueDate = $v.lastDueDate;
      _nextDueDate = $v.nextDueDate;
      _nextNumber = $v.nextNumber;
      _paidCount = $v.paidCount;
      _remainingCents = $v.remainingCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SchedulePurchase other) {
    _$v = other as _$SchedulePurchase;
  }

  @override
  void update(void Function(SchedulePurchaseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SchedulePurchase build() => _build();

  _$SchedulePurchase _build() {
    _$SchedulePurchase _$result;
    try {
      _$result = _$v ??
          _$SchedulePurchase._(
            cardId: cardId,
            category: category.build(),
            description: BuiltValueNullFieldError.checkNotNull(
                description, r'SchedulePurchase', 'description'),
            expenseId: BuiltValueNullFieldError.checkNotNull(
                expenseId, r'SchedulePurchase', 'expenseId'),
            installmentCents: BuiltValueNullFieldError.checkNotNull(
                installmentCents, r'SchedulePurchase', 'installmentCents'),
            installmentCount: BuiltValueNullFieldError.checkNotNull(
                installmentCount, r'SchedulePurchase', 'installmentCount'),
            lastDueDate: BuiltValueNullFieldError.checkNotNull(
                lastDueDate, r'SchedulePurchase', 'lastDueDate'),
            nextDueDate: BuiltValueNullFieldError.checkNotNull(
                nextDueDate, r'SchedulePurchase', 'nextDueDate'),
            nextNumber: BuiltValueNullFieldError.checkNotNull(
                nextNumber, r'SchedulePurchase', 'nextNumber'),
            paidCount: BuiltValueNullFieldError.checkNotNull(
                paidCount, r'SchedulePurchase', 'paidCount'),
            remainingCents: BuiltValueNullFieldError.checkNotNull(
                remainingCents, r'SchedulePurchase', 'remainingCents'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'category';
        category.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SchedulePurchase', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
