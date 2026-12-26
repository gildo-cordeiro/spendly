// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const GoalStatusEnum _$goalStatusEnum_IN_PROGRESS =
    const GoalStatusEnum._('IN_PROGRESS');
const GoalStatusEnum _$goalStatusEnum_ACHIEVED =
    const GoalStatusEnum._('ACHIEVED');
const GoalStatusEnum _$goalStatusEnum_OVERDUE =
    const GoalStatusEnum._('OVERDUE');

GoalStatusEnum _$goalStatusEnumValueOf(String name) {
  switch (name) {
    case 'IN_PROGRESS':
      return _$goalStatusEnum_IN_PROGRESS;
    case 'ACHIEVED':
      return _$goalStatusEnum_ACHIEVED;
    case 'OVERDUE':
      return _$goalStatusEnum_OVERDUE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<GoalStatusEnum> _$goalStatusEnumValues =
    BuiltSet<GoalStatusEnum>(const <GoalStatusEnum>[
  _$goalStatusEnum_IN_PROGRESS,
  _$goalStatusEnum_ACHIEVED,
  _$goalStatusEnum_OVERDUE,
]);

Serializer<GoalStatusEnum> _$goalStatusEnumSerializer =
    _$GoalStatusEnumSerializer();

class _$GoalStatusEnumSerializer
    implements PrimitiveSerializer<GoalStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'IN_PROGRESS': 'IN_PROGRESS',
    'ACHIEVED': 'ACHIEVED',
    'OVERDUE': 'OVERDUE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'IN_PROGRESS': 'IN_PROGRESS',
    'ACHIEVED': 'ACHIEVED',
    'OVERDUE': 'OVERDUE',
  };

  @override
  final Iterable<Type> types = const <Type>[GoalStatusEnum];
  @override
  final String wireName = 'GoalStatusEnum';

  @override
  Object serialize(Serializers serializers, GoalStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  GoalStatusEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      GoalStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Goal extends Goal {
  @override
  final bool archived;
  @override
  final int? cdiPercent;
  @override
  final int? coverageMonthsHundredths;
  @override
  final DateTime createdAt;
  @override
  final Date? deadline;
  @override
  final bool emergencyReserve;
  @override
  final String id;
  @override
  final int? monthlyEssentialCents;
  @override
  final String name;
  @override
  final int progressBasisPoints;
  @override
  final int remainingCents;
  @override
  final int? reserveTargetMonths;
  @override
  final int savedCents;
  @override
  final GoalStatusEnum status;
  @override
  final int targetCents;
  @override
  final YieldEstimate? yieldEstimate;

  factory _$Goal([void Function(GoalBuilder)? updates]) =>
      (GoalBuilder()..update(updates))._build();

  _$Goal._(
      {required this.archived,
      this.cdiPercent,
      this.coverageMonthsHundredths,
      required this.createdAt,
      this.deadline,
      required this.emergencyReserve,
      required this.id,
      this.monthlyEssentialCents,
      required this.name,
      required this.progressBasisPoints,
      required this.remainingCents,
      this.reserveTargetMonths,
      required this.savedCents,
      required this.status,
      required this.targetCents,
      this.yieldEstimate})
      : super._();
  @override
  Goal rebuild(void Function(GoalBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GoalBuilder toBuilder() => GoalBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Goal &&
        archived == other.archived &&
        cdiPercent == other.cdiPercent &&
        coverageMonthsHundredths == other.coverageMonthsHundredths &&
        createdAt == other.createdAt &&
        deadline == other.deadline &&
        emergencyReserve == other.emergencyReserve &&
        id == other.id &&
        monthlyEssentialCents == other.monthlyEssentialCents &&
        name == other.name &&
        progressBasisPoints == other.progressBasisPoints &&
        remainingCents == other.remainingCents &&
        reserveTargetMonths == other.reserveTargetMonths &&
        savedCents == other.savedCents &&
        status == other.status &&
        targetCents == other.targetCents &&
        yieldEstimate == other.yieldEstimate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, archived.hashCode);
    _$hash = $jc(_$hash, cdiPercent.hashCode);
    _$hash = $jc(_$hash, coverageMonthsHundredths.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, deadline.hashCode);
    _$hash = $jc(_$hash, emergencyReserve.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, monthlyEssentialCents.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, progressBasisPoints.hashCode);
    _$hash = $jc(_$hash, remainingCents.hashCode);
    _$hash = $jc(_$hash, reserveTargetMonths.hashCode);
    _$hash = $jc(_$hash, savedCents.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, targetCents.hashCode);
    _$hash = $jc(_$hash, yieldEstimate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Goal')
          ..add('archived', archived)
          ..add('cdiPercent', cdiPercent)
          ..add('coverageMonthsHundredths', coverageMonthsHundredths)
          ..add('createdAt', createdAt)
          ..add('deadline', deadline)
          ..add('emergencyReserve', emergencyReserve)
          ..add('id', id)
          ..add('monthlyEssentialCents', monthlyEssentialCents)
          ..add('name', name)
          ..add('progressBasisPoints', progressBasisPoints)
          ..add('remainingCents', remainingCents)
          ..add('reserveTargetMonths', reserveTargetMonths)
          ..add('savedCents', savedCents)
          ..add('status', status)
          ..add('targetCents', targetCents)
          ..add('yieldEstimate', yieldEstimate))
        .toString();
  }
}

class GoalBuilder implements Builder<Goal, GoalBuilder> {
  _$Goal? _$v;

  bool? _archived;
  bool? get archived => _$this._archived;
  set archived(bool? archived) => _$this._archived = archived;

  int? _cdiPercent;
  int? get cdiPercent => _$this._cdiPercent;
  set cdiPercent(int? cdiPercent) => _$this._cdiPercent = cdiPercent;

  int? _coverageMonthsHundredths;
  int? get coverageMonthsHundredths => _$this._coverageMonthsHundredths;
  set coverageMonthsHundredths(int? coverageMonthsHundredths) =>
      _$this._coverageMonthsHundredths = coverageMonthsHundredths;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  Date? _deadline;
  Date? get deadline => _$this._deadline;
  set deadline(Date? deadline) => _$this._deadline = deadline;

  bool? _emergencyReserve;
  bool? get emergencyReserve => _$this._emergencyReserve;
  set emergencyReserve(bool? emergencyReserve) =>
      _$this._emergencyReserve = emergencyReserve;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  int? _monthlyEssentialCents;
  int? get monthlyEssentialCents => _$this._monthlyEssentialCents;
  set monthlyEssentialCents(int? monthlyEssentialCents) =>
      _$this._monthlyEssentialCents = monthlyEssentialCents;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _progressBasisPoints;
  int? get progressBasisPoints => _$this._progressBasisPoints;
  set progressBasisPoints(int? progressBasisPoints) =>
      _$this._progressBasisPoints = progressBasisPoints;

  int? _remainingCents;
  int? get remainingCents => _$this._remainingCents;
  set remainingCents(int? remainingCents) =>
      _$this._remainingCents = remainingCents;

  int? _reserveTargetMonths;
  int? get reserveTargetMonths => _$this._reserveTargetMonths;
  set reserveTargetMonths(int? reserveTargetMonths) =>
      _$this._reserveTargetMonths = reserveTargetMonths;

  int? _savedCents;
  int? get savedCents => _$this._savedCents;
  set savedCents(int? savedCents) => _$this._savedCents = savedCents;

  GoalStatusEnum? _status;
  GoalStatusEnum? get status => _$this._status;
  set status(GoalStatusEnum? status) => _$this._status = status;

  int? _targetCents;
  int? get targetCents => _$this._targetCents;
  set targetCents(int? targetCents) => _$this._targetCents = targetCents;

  YieldEstimateBuilder? _yieldEstimate;
  YieldEstimateBuilder get yieldEstimate =>
      _$this._yieldEstimate ??= YieldEstimateBuilder();
  set yieldEstimate(YieldEstimateBuilder? yieldEstimate) =>
      _$this._yieldEstimate = yieldEstimate;

  GoalBuilder() {
    Goal._defaults(this);
  }

  GoalBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _archived = $v.archived;
      _cdiPercent = $v.cdiPercent;
      _coverageMonthsHundredths = $v.coverageMonthsHundredths;
      _createdAt = $v.createdAt;
      _deadline = $v.deadline;
      _emergencyReserve = $v.emergencyReserve;
      _id = $v.id;
      _monthlyEssentialCents = $v.monthlyEssentialCents;
      _name = $v.name;
      _progressBasisPoints = $v.progressBasisPoints;
      _remainingCents = $v.remainingCents;
      _reserveTargetMonths = $v.reserveTargetMonths;
      _savedCents = $v.savedCents;
      _status = $v.status;
      _targetCents = $v.targetCents;
      _yieldEstimate = $v.yieldEstimate?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Goal other) {
    _$v = other as _$Goal;
  }

  @override
  void update(void Function(GoalBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Goal build() => _build();

  _$Goal _build() {
    _$Goal _$result;
    try {
      _$result = _$v ??
          _$Goal._(
            archived: BuiltValueNullFieldError.checkNotNull(
                archived, r'Goal', 'archived'),
            cdiPercent: cdiPercent,
            coverageMonthsHundredths: coverageMonthsHundredths,
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'Goal', 'createdAt'),
            deadline: deadline,
            emergencyReserve: BuiltValueNullFieldError.checkNotNull(
                emergencyReserve, r'Goal', 'emergencyReserve'),
            id: BuiltValueNullFieldError.checkNotNull(id, r'Goal', 'id'),
            monthlyEssentialCents: monthlyEssentialCents,
            name: BuiltValueNullFieldError.checkNotNull(name, r'Goal', 'name'),
            progressBasisPoints: BuiltValueNullFieldError.checkNotNull(
                progressBasisPoints, r'Goal', 'progressBasisPoints'),
            remainingCents: BuiltValueNullFieldError.checkNotNull(
                remainingCents, r'Goal', 'remainingCents'),
            reserveTargetMonths: reserveTargetMonths,
            savedCents: BuiltValueNullFieldError.checkNotNull(
                savedCents, r'Goal', 'savedCents'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'Goal', 'status'),
            targetCents: BuiltValueNullFieldError.checkNotNull(
                targetCents, r'Goal', 'targetCents'),
            yieldEstimate: _yieldEstimate?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'yieldEstimate';
        _yieldEstimate?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(r'Goal', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
