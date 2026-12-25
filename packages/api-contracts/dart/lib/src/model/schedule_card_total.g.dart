// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_card_total.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ScheduleCardTotal extends ScheduleCardTotal {
  @override
  final String? cardId;
  @override
  final int endingCents;
  @override
  final int endingCount;
  @override
  final int pendingCents;
  @override
  final int totalCents;

  factory _$ScheduleCardTotal(
          [void Function(ScheduleCardTotalBuilder)? updates]) =>
      (ScheduleCardTotalBuilder()..update(updates))._build();

  _$ScheduleCardTotal._(
      {this.cardId,
      required this.endingCents,
      required this.endingCount,
      required this.pendingCents,
      required this.totalCents})
      : super._();
  @override
  ScheduleCardTotal rebuild(void Function(ScheduleCardTotalBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ScheduleCardTotalBuilder toBuilder() =>
      ScheduleCardTotalBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ScheduleCardTotal &&
        cardId == other.cardId &&
        endingCents == other.endingCents &&
        endingCount == other.endingCount &&
        pendingCents == other.pendingCents &&
        totalCents == other.totalCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, cardId.hashCode);
    _$hash = $jc(_$hash, endingCents.hashCode);
    _$hash = $jc(_$hash, endingCount.hashCode);
    _$hash = $jc(_$hash, pendingCents.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ScheduleCardTotal')
          ..add('cardId', cardId)
          ..add('endingCents', endingCents)
          ..add('endingCount', endingCount)
          ..add('pendingCents', pendingCents)
          ..add('totalCents', totalCents))
        .toString();
  }
}

class ScheduleCardTotalBuilder
    implements Builder<ScheduleCardTotal, ScheduleCardTotalBuilder> {
  _$ScheduleCardTotal? _$v;

  String? _cardId;
  String? get cardId => _$this._cardId;
  set cardId(String? cardId) => _$this._cardId = cardId;

  int? _endingCents;
  int? get endingCents => _$this._endingCents;
  set endingCents(int? endingCents) => _$this._endingCents = endingCents;

  int? _endingCount;
  int? get endingCount => _$this._endingCount;
  set endingCount(int? endingCount) => _$this._endingCount = endingCount;

  int? _pendingCents;
  int? get pendingCents => _$this._pendingCents;
  set pendingCents(int? pendingCents) => _$this._pendingCents = pendingCents;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  ScheduleCardTotalBuilder() {
    ScheduleCardTotal._defaults(this);
  }

  ScheduleCardTotalBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _cardId = $v.cardId;
      _endingCents = $v.endingCents;
      _endingCount = $v.endingCount;
      _pendingCents = $v.pendingCents;
      _totalCents = $v.totalCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ScheduleCardTotal other) {
    _$v = other as _$ScheduleCardTotal;
  }

  @override
  void update(void Function(ScheduleCardTotalBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ScheduleCardTotal build() => _build();

  _$ScheduleCardTotal _build() {
    final _$result = _$v ??
        _$ScheduleCardTotal._(
          cardId: cardId,
          endingCents: BuiltValueNullFieldError.checkNotNull(
              endingCents, r'ScheduleCardTotal', 'endingCents'),
          endingCount: BuiltValueNullFieldError.checkNotNull(
              endingCount, r'ScheduleCardTotal', 'endingCount'),
          pendingCents: BuiltValueNullFieldError.checkNotNull(
              pendingCents, r'ScheduleCardTotal', 'pendingCents'),
          totalCents: BuiltValueNullFieldError.checkNotNull(
              totalCents, r'ScheduleCardTotal', 'totalCents'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
