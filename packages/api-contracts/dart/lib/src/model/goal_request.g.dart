// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GoalRequest extends GoalRequest {
  @override
  final Date? deadline;
  @override
  final String name;
  @override
  final int targetCents;

  factory _$GoalRequest([void Function(GoalRequestBuilder)? updates]) =>
      (GoalRequestBuilder()..update(updates))._build();

  _$GoalRequest._(
      {this.deadline, required this.name, required this.targetCents})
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
        deadline == other.deadline &&
        name == other.name &&
        targetCents == other.targetCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, deadline.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, targetCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GoalRequest')
          ..add('deadline', deadline)
          ..add('name', name)
          ..add('targetCents', targetCents))
        .toString();
  }
}

class GoalRequestBuilder implements Builder<GoalRequest, GoalRequestBuilder> {
  _$GoalRequest? _$v;

  Date? _deadline;
  Date? get deadline => _$this._deadline;
  set deadline(Date? deadline) => _$this._deadline = deadline;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _targetCents;
  int? get targetCents => _$this._targetCents;
  set targetCents(int? targetCents) => _$this._targetCents = targetCents;

  GoalRequestBuilder() {
    GoalRequest._defaults(this);
  }

  GoalRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _deadline = $v.deadline;
      _name = $v.name;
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
          deadline: deadline,
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'GoalRequest', 'name'),
          targetCents: BuiltValueNullFieldError.checkNotNull(
              targetCents, r'GoalRequest', 'targetCents'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
