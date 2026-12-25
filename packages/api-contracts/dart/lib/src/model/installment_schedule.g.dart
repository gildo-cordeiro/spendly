// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'installment_schedule.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$InstallmentSchedule extends InstallmentSchedule {
  @override
  final BuiltList<Card> cards;
  @override
  final String from;
  @override
  final BuiltList<ScheduleMonth> months;
  @override
  final BuiltList<SchedulePurchase> purchases;

  factory _$InstallmentSchedule(
          [void Function(InstallmentScheduleBuilder)? updates]) =>
      (InstallmentScheduleBuilder()..update(updates))._build();

  _$InstallmentSchedule._(
      {required this.cards,
      required this.from,
      required this.months,
      required this.purchases})
      : super._();
  @override
  InstallmentSchedule rebuild(
          void Function(InstallmentScheduleBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InstallmentScheduleBuilder toBuilder() =>
      InstallmentScheduleBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InstallmentSchedule &&
        cards == other.cards &&
        from == other.from &&
        months == other.months &&
        purchases == other.purchases;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, cards.hashCode);
    _$hash = $jc(_$hash, from.hashCode);
    _$hash = $jc(_$hash, months.hashCode);
    _$hash = $jc(_$hash, purchases.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InstallmentSchedule')
          ..add('cards', cards)
          ..add('from', from)
          ..add('months', months)
          ..add('purchases', purchases))
        .toString();
  }
}

class InstallmentScheduleBuilder
    implements Builder<InstallmentSchedule, InstallmentScheduleBuilder> {
  _$InstallmentSchedule? _$v;

  ListBuilder<Card>? _cards;
  ListBuilder<Card> get cards => _$this._cards ??= ListBuilder<Card>();
  set cards(ListBuilder<Card>? cards) => _$this._cards = cards;

  String? _from;
  String? get from => _$this._from;
  set from(String? from) => _$this._from = from;

  ListBuilder<ScheduleMonth>? _months;
  ListBuilder<ScheduleMonth> get months =>
      _$this._months ??= ListBuilder<ScheduleMonth>();
  set months(ListBuilder<ScheduleMonth>? months) => _$this._months = months;

  ListBuilder<SchedulePurchase>? _purchases;
  ListBuilder<SchedulePurchase> get purchases =>
      _$this._purchases ??= ListBuilder<SchedulePurchase>();
  set purchases(ListBuilder<SchedulePurchase>? purchases) =>
      _$this._purchases = purchases;

  InstallmentScheduleBuilder() {
    InstallmentSchedule._defaults(this);
  }

  InstallmentScheduleBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _cards = $v.cards.toBuilder();
      _from = $v.from;
      _months = $v.months.toBuilder();
      _purchases = $v.purchases.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InstallmentSchedule other) {
    _$v = other as _$InstallmentSchedule;
  }

  @override
  void update(void Function(InstallmentScheduleBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InstallmentSchedule build() => _build();

  _$InstallmentSchedule _build() {
    _$InstallmentSchedule _$result;
    try {
      _$result = _$v ??
          _$InstallmentSchedule._(
            cards: cards.build(),
            from: BuiltValueNullFieldError.checkNotNull(
                from, r'InstallmentSchedule', 'from'),
            months: months.build(),
            purchases: purchases.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'cards';
        cards.build();

        _$failedField = 'months';
        months.build();
        _$failedField = 'purchases';
        purchases.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'InstallmentSchedule', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
