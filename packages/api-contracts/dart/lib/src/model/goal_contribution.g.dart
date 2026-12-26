// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_contribution.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GoalContribution extends GoalContribution {
  @override
  final int amountCents;
  @override
  final DateTime createdAt;
  @override
  final Date date;
  @override
  final String id;
  @override
  final String? note;
  @override
  final String registeredBy;
  @override
  final String registeredByName;

  factory _$GoalContribution(
          [void Function(GoalContributionBuilder)? updates]) =>
      (GoalContributionBuilder()..update(updates))._build();

  _$GoalContribution._(
      {required this.amountCents,
      required this.createdAt,
      required this.date,
      required this.id,
      this.note,
      required this.registeredBy,
      required this.registeredByName})
      : super._();
  @override
  GoalContribution rebuild(void Function(GoalContributionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GoalContributionBuilder toBuilder() =>
      GoalContributionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GoalContribution &&
        amountCents == other.amountCents &&
        createdAt == other.createdAt &&
        date == other.date &&
        id == other.id &&
        note == other.note &&
        registeredBy == other.registeredBy &&
        registeredByName == other.registeredByName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, registeredBy.hashCode);
    _$hash = $jc(_$hash, registeredByName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GoalContribution')
          ..add('amountCents', amountCents)
          ..add('createdAt', createdAt)
          ..add('date', date)
          ..add('id', id)
          ..add('note', note)
          ..add('registeredBy', registeredBy)
          ..add('registeredByName', registeredByName))
        .toString();
  }
}

class GoalContributionBuilder
    implements Builder<GoalContribution, GoalContributionBuilder> {
  _$GoalContribution? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  String? _registeredBy;
  String? get registeredBy => _$this._registeredBy;
  set registeredBy(String? registeredBy) => _$this._registeredBy = registeredBy;

  String? _registeredByName;
  String? get registeredByName => _$this._registeredByName;
  set registeredByName(String? registeredByName) =>
      _$this._registeredByName = registeredByName;

  GoalContributionBuilder() {
    GoalContribution._defaults(this);
  }

  GoalContributionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _createdAt = $v.createdAt;
      _date = $v.date;
      _id = $v.id;
      _note = $v.note;
      _registeredBy = $v.registeredBy;
      _registeredByName = $v.registeredByName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GoalContribution other) {
    _$v = other as _$GoalContribution;
  }

  @override
  void update(void Function(GoalContributionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GoalContribution build() => _build();

  _$GoalContribution _build() {
    final _$result = _$v ??
        _$GoalContribution._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'GoalContribution', 'amountCents'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'GoalContribution', 'createdAt'),
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'GoalContribution', 'date'),
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'GoalContribution', 'id'),
          note: note,
          registeredBy: BuiltValueNullFieldError.checkNotNull(
              registeredBy, r'GoalContribution', 'registeredBy'),
          registeredByName: BuiltValueNullFieldError.checkNotNull(
              registeredByName, r'GoalContribution', 'registeredByName'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
