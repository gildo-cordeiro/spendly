// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GoalRequest extends GoalRequest {
  @override
  final int? cdiPercent;
  @override
  final Date? deadline;
  @override
  final bool? emergencyReserve;
  @override
  final String name;
  @override
  final int? reserveTargetMonths;
  @override
  final int? targetCents;

  factory _$GoalRequest([void Function(GoalRequestBuilder)? updates]) =>
      (GoalRequestBuilder()..update(updates))._build();

  _$GoalRequest._(
      {this.cdiPercent,
      this.deadline,
      this.emergencyReserve,
      required this.name,
      this.reserveTargetMonths,
      this.targetCents})
      : super._();
  @override
  GoalRequest rebuild(void Function(GoalRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GoalRequestBuilder toBuilder() => GoalRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GoalRequest &&
        cdiPercent == other.cdiPercent &&
        deadline == other.deadline &&
        emergencyReserve == other.emergencyReserve &&
        name == other.name &&
        reserveTargetMonths == other.reserveTargetMonths &&
        targetCents == other.targetCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, cdiPercent.hashCode);
    _$hash = $jc(_$hash, deadline.hashCode);
    _$hash = $jc(_$hash, emergencyReserve.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, reserveTargetMonths.hashCode);
    _$hash = $jc(_$hash, targetCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GoalRequest')
          ..add('cdiPercent', cdiPercent)
          ..add('deadline', deadline)
          ..add('emergencyReserve', emergencyReserve)
          ..add('name', name)
          ..add('reserveTargetMonths', reserveTargetMonths)
          ..add('targetCents', targetCents))
        .toString();
  }
}

class GoalRequestBuilder implements Builder<GoalRequest, GoalRequestBuilder> {
  _$GoalRequest? _$v;

  int? _cdiPercent;
  int? get cdiPercent => _$this._cdiPercent;
  set cdiPercent(int? cdiPercent) => _$this._cdiPercent = cdiPercent;

  Date? _deadline;
  Date? get deadline => _$this._deadline;
  set deadline(Date? deadline) => _$this._deadline = deadline;

  bool? _emergencyReserve;
  bool? get emergencyReserve => _$this._emergencyReserve;
  set emergencyReserve(bool? emergencyReserve) =>
      _$this._emergencyReserve = emergencyReserve;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _reserveTargetMonths;
  int? get reserveTargetMonths => _$this._reserveTargetMonths;
  set reserveTargetMonths(int? reserveTargetMonths) =>
      _$this._reserveTargetMonths = reserveTargetMonths;

  int? _targetCents;
  int? get targetCents => _$this._targetCents;
  set targetCents(int? targetCents) => _$this._targetCents = targetCents;

  GoalRequestBuilder() {
    GoalRequest._defaults(this);
  }

  GoalRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _cdiPercent = $v.cdiPercent;
      _deadline = $v.deadline;
      _emergencyReserve = $v.emergencyReserve;
      _name = $v.name;
      _reserveTargetMonths = $v.reserveTargetMonths;
      _targetCents = $v.targetCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GoalRequest other) {
    _$v = other as _$GoalRequest;
  }

  @override
  void update(void Function(GoalRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GoalRequest build() => _build();

  _$GoalRequest _build() {
    final _$result = _$v ??
        _$GoalRequest._(
          cdiPercent: cdiPercent,
          deadline: deadline,
          emergencyReserve: emergencyReserve,
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'GoalRequest', 'name'),
          reserveTargetMonths: reserveTargetMonths,
          targetCents: targetCents,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
