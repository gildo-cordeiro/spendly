// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'next_month_recurring.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NextMonthRecurring extends NextMonthRecurring {
  @override
  final BuiltList<RecurringCommitment> items;
  @override
  final int totalCents;

  factory _$NextMonthRecurring(
          [void Function(NextMonthRecurringBuilder)? updates]) =>
      (NextMonthRecurringBuilder()..update(updates))._build();

  _$NextMonthRecurring._({required this.items, required this.totalCents})
      : super._();
  @override
  NextMonthRecurring rebuild(
          void Function(NextMonthRecurringBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NextMonthRecurringBuilder toBuilder() =>
      NextMonthRecurringBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NextMonthRecurring &&
        items == other.items &&
        totalCents == other.totalCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NextMonthRecurring')
          ..add('items', items)
          ..add('totalCents', totalCents))
        .toString();
  }
}

class NextMonthRecurringBuilder
    implements Builder<NextMonthRecurring, NextMonthRecurringBuilder> {
  _$NextMonthRecurring? _$v;

  ListBuilder<RecurringCommitment>? _items;
  ListBuilder<RecurringCommitment> get items =>
      _$this._items ??= ListBuilder<RecurringCommitment>();
  set items(ListBuilder<RecurringCommitment>? items) => _$this._items = items;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  NextMonthRecurringBuilder() {
    NextMonthRecurring._defaults(this);
  }

  NextMonthRecurringBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _totalCents = $v.totalCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NextMonthRecurring other) {
    _$v = other as _$NextMonthRecurring;
  }

  @override
  void update(void Function(NextMonthRecurringBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NextMonthRecurring build() => _build();

  _$NextMonthRecurring _build() {
    _$NextMonthRecurring _$result;
    try {
      _$result = _$v ??
          _$NextMonthRecurring._(
            items: items.build(),
            totalCents: BuiltValueNullFieldError.checkNotNull(
                totalCents, r'NextMonthRecurring', 'totalCents'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'NextMonthRecurring', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
