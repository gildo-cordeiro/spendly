// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ScheduleItem extends ScheduleItem {
  @override
  final int amountCents;
  @override
  final String? cardId;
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
  final bool last;
  @override
  final int number;
  @override
  final bool paid;

  factory _$ScheduleItem([void Function(ScheduleItemBuilder)? updates]) =>
      (ScheduleItemBuilder()..update(updates))._build();

  _$ScheduleItem._(
      {required this.amountCents,
      this.cardId,
      required this.category,
      required this.description,
      required this.dueDate,
      required this.expenseId,
      required this.installmentCount,
      required this.last,
      required this.number,
      required this.paid})
      : super._();
  @override
  ScheduleItem rebuild(void Function(ScheduleItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ScheduleItemBuilder toBuilder() => ScheduleItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ScheduleItem &&
        amountCents == other.amountCents &&
        cardId == other.cardId &&
        category == other.category &&
        description == other.description &&
        dueDate == other.dueDate &&
        expenseId == other.expenseId &&
        installmentCount == other.installmentCount &&
        last == other.last &&
        number == other.number &&
        paid == other.paid;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, cardId.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, dueDate.hashCode);
    _$hash = $jc(_$hash, expenseId.hashCode);
    _$hash = $jc(_$hash, installmentCount.hashCode);
    _$hash = $jc(_$hash, last.hashCode);
    _$hash = $jc(_$hash, number.hashCode);
    _$hash = $jc(_$hash, paid.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ScheduleItem')
          ..add('amountCents', amountCents)
          ..add('cardId', cardId)
          ..add('category', category)
          ..add('description', description)
          ..add('dueDate', dueDate)
          ..add('expenseId', expenseId)
          ..add('installmentCount', installmentCount)
          ..add('last', last)
          ..add('number', number)
          ..add('paid', paid))
        .toString();
  }
}

class ScheduleItemBuilder
    implements Builder<ScheduleItem, ScheduleItemBuilder> {
  _$ScheduleItem? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  String? _cardId;
  String? get cardId => _$this._cardId;
  set cardId(String? cardId) => _$this._cardId = cardId;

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

  bool? _last;
  bool? get last => _$this._last;
  set last(bool? last) => _$this._last = last;

  int? _number;
  int? get number => _$this._number;
  set number(int? number) => _$this._number = number;

  bool? _paid;
  bool? get paid => _$this._paid;
  set paid(bool? paid) => _$this._paid = paid;

  ScheduleItemBuilder() {
    ScheduleItem._defaults(this);
  }

  ScheduleItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _cardId = $v.cardId;
      _category = $v.category.toBuilder();
      _description = $v.description;
      _dueDate = $v.dueDate;
      _expenseId = $v.expenseId;
      _installmentCount = $v.installmentCount;
      _last = $v.last;
      _number = $v.number;
      _paid = $v.paid;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ScheduleItem other) {
    _$v = other as _$ScheduleItem;
  }

  @override
  void update(void Function(ScheduleItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ScheduleItem build() => _build();

  _$ScheduleItem _build() {
    _$ScheduleItem _$result;
    try {
      _$result = _$v ??
          _$ScheduleItem._(
            amountCents: BuiltValueNullFieldError.checkNotNull(
                amountCents, r'ScheduleItem', 'amountCents'),
            cardId: cardId,
            category: category.build(),
            description: BuiltValueNullFieldError.checkNotNull(
                description, r'ScheduleItem', 'description'),
            dueDate: BuiltValueNullFieldError.checkNotNull(
                dueDate, r'ScheduleItem', 'dueDate'),
            expenseId: BuiltValueNullFieldError.checkNotNull(
                expenseId, r'ScheduleItem', 'expenseId'),
            installmentCount: BuiltValueNullFieldError.checkNotNull(
                installmentCount, r'ScheduleItem', 'installmentCount'),
            last: BuiltValueNullFieldError.checkNotNull(
                last, r'ScheduleItem', 'last'),
            number: BuiltValueNullFieldError.checkNotNull(
                number, r'ScheduleItem', 'number'),
            paid: BuiltValueNullFieldError.checkNotNull(
                paid, r'ScheduleItem', 'paid'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'category';
        category.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ScheduleItem', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
