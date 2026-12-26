// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_contribution.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const GoalContributionKindEnum _$goalContributionKindEnum_DEPOSIT =
    const GoalContributionKindEnum._('DEPOSIT');
const GoalContributionKindEnum _$goalContributionKindEnum_WITHDRAWAL =
    const GoalContributionKindEnum._('WITHDRAWAL');
const GoalContributionKindEnum _$goalContributionKindEnum_YIELD =
    const GoalContributionKindEnum._('YIELD');

GoalContributionKindEnum _$goalContributionKindEnumValueOf(String name) {
  switch (name) {
    case 'DEPOSIT':
      return _$goalContributionKindEnum_DEPOSIT;
    case 'WITHDRAWAL':
      return _$goalContributionKindEnum_WITHDRAWAL;
    case 'YIELD':
      return _$goalContributionKindEnum_YIELD;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<GoalContributionKindEnum> _$goalContributionKindEnumValues =
    BuiltSet<GoalContributionKindEnum>(const <GoalContributionKindEnum>[
  _$goalContributionKindEnum_DEPOSIT,
  _$goalContributionKindEnum_WITHDRAWAL,
  _$goalContributionKindEnum_YIELD,
]);

Serializer<GoalContributionKindEnum> _$goalContributionKindEnumSerializer =
    _$GoalContributionKindEnumSerializer();

class _$GoalContributionKindEnumSerializer
    implements PrimitiveSerializer<GoalContributionKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'DEPOSIT': 'DEPOSIT',
    'WITHDRAWAL': 'WITHDRAWAL',
    'YIELD': 'YIELD',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'DEPOSIT': 'DEPOSIT',
    'WITHDRAWAL': 'WITHDRAWAL',
    'YIELD': 'YIELD',
  };

  @override
  final Iterable<Type> types = const <Type>[GoalContributionKindEnum];
  @override
  final String wireName = 'GoalContributionKindEnum';

  @override
  Object serialize(Serializers serializers, GoalContributionKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  GoalContributionKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      GoalContributionKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$GoalContribution extends GoalContribution {
  @override
  final int amountCents;
  @override
  final bool automatic;
  @override
  final DateTime createdAt;
  @override
  final Date date;
  @override
  final String id;
  @override
  final GoalContributionKindEnum kind;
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
      required this.automatic,
      required this.createdAt,
      required this.date,
      required this.id,
      required this.kind,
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
        automatic == other.automatic &&
        createdAt == other.createdAt &&
        date == other.date &&
        id == other.id &&
        kind == other.kind &&
        note == other.note &&
        registeredBy == other.registeredBy &&
        registeredByName == other.registeredByName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, automatic.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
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
          ..add('automatic', automatic)
          ..add('createdAt', createdAt)
          ..add('date', date)
          ..add('id', id)
          ..add('kind', kind)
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

  bool? _automatic;
  bool? get automatic => _$this._automatic;
  set automatic(bool? automatic) => _$this._automatic = automatic;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  GoalContributionKindEnum? _kind;
  GoalContributionKindEnum? get kind => _$this._kind;
  set kind(GoalContributionKindEnum? kind) => _$this._kind = kind;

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
      _automatic = $v.automatic;
      _createdAt = $v.createdAt;
      _date = $v.date;
      _id = $v.id;
      _kind = $v.kind;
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
          automatic: BuiltValueNullFieldError.checkNotNull(
              automatic, r'GoalContribution', 'automatic'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'GoalContribution', 'createdAt'),
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'GoalContribution', 'date'),
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'GoalContribution', 'id'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'GoalContribution', 'kind'),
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
