// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_month.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ScheduleMonth extends ScheduleMonth {
  @override
  final BuiltList<ScheduleCardTotal> byCard;
  @override
  final int endingCents;
  @override
  final int endingCount;
  @override
  final BuiltList<ScheduleItem> items;
  @override
  final String month;
  @override
  final int pendingCents;
  @override
  final int totalCents;

  factory _$ScheduleMonth([void Function(ScheduleMonthBuilder)? updates]) =>
      (ScheduleMonthBuilder()..update(updates))._build();

  _$ScheduleMonth._(
      {required this.byCard,
      required this.endingCents,
      required this.endingCount,
      required this.items,
      required this.month,
      required this.pendingCents,
      required this.totalCents})
      : super._();
  @override
  ScheduleMonth rebuild(void Function(ScheduleMonthBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ScheduleMonthBuilder toBuilder() => ScheduleMonthBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ScheduleMonth &&
        byCard == other.byCard &&
        endingCents == other.endingCents &&
        endingCount == other.endingCount &&
        items == other.items &&
        month == other.month &&
        pendingCents == other.pendingCents &&
        totalCents == other.totalCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, byCard.hashCode);
    _$hash = $jc(_$hash, endingCents.hashCode);
    _$hash = $jc(_$hash, endingCount.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, pendingCents.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ScheduleMonth')
          ..add('byCard', byCard)
          ..add('endingCents', endingCents)
          ..add('endingCount', endingCount)
          ..add('items', items)
          ..add('month', month)
          ..add('pendingCents', pendingCents)
          ..add('totalCents', totalCents))
        .toString();
  }
}

class ScheduleMonthBuilder
    implements Builder<ScheduleMonth, ScheduleMonthBuilder> {
  _$ScheduleMonth? _$v;

  ListBuilder<ScheduleCardTotal>? _byCard;
  ListBuilder<ScheduleCardTotal> get byCard =>
      _$this._byCard ??= ListBuilder<ScheduleCardTotal>();
  set byCard(ListBuilder<ScheduleCardTotal>? byCard) => _$this._byCard = byCard;

  int? _endingCents;
  int? get endingCents => _$this._endingCents;
  set endingCents(int? endingCents) => _$this._endingCents = endingCents;

  int? _endingCount;
  int? get endingCount => _$this._endingCount;
  set endingCount(int? endingCount) => _$this._endingCount = endingCount;

  ListBuilder<ScheduleItem>? _items;
  ListBuilder<ScheduleItem> get items =>
      _$this._items ??= ListBuilder<ScheduleItem>();
  set items(ListBuilder<ScheduleItem>? items) => _$this._items = items;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  int? _pendingCents;
  int? get pendingCents => _$this._pendingCents;
  set pendingCents(int? pendingCents) => _$this._pendingCents = pendingCents;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  ScheduleMonthBuilder() {
    ScheduleMonth._defaults(this);
  }

  ScheduleMonthBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _byCard = $v.byCard.toBuilder();
      _endingCents = $v.endingCents;
      _endingCount = $v.endingCount;
      _items = $v.items.toBuilder();
      _month = $v.month;
      _pendingCents = $v.pendingCents;
      _totalCents = $v.totalCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ScheduleMonth other) {
    _$v = other as _$ScheduleMonth;
  }

  @override
  void update(void Function(ScheduleMonthBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ScheduleMonth build() => _build();

  _$ScheduleMonth _build() {
    _$ScheduleMonth _$result;
    try {
      _$result = _$v ??
          _$ScheduleMonth._(
            byCard: byCard.build(),
            endingCents: BuiltValueNullFieldError.checkNotNull(
                endingCents, r'ScheduleMonth', 'endingCents'),
            endingCount: BuiltValueNullFieldError.checkNotNull(
                endingCount, r'ScheduleMonth', 'endingCount'),
            items: items.build(),
            month: BuiltValueNullFieldError.checkNotNull(
                month, r'ScheduleMonth', 'month'),
            pendingCents: BuiltValueNullFieldError.checkNotNull(
                pendingCents, r'ScheduleMonth', 'pendingCents'),
            totalCents: BuiltValueNullFieldError.checkNotNull(
                totalCents, r'ScheduleMonth', 'totalCents'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'byCard';
        byCard.build();

        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ScheduleMonth', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
