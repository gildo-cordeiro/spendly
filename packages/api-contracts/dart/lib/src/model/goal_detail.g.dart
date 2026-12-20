// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_detail.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GoalDetail extends GoalDetail {
  @override
  final BuiltList<GoalContribution> contributions;
  @override
  final Goal goal;

  factory _$GoalDetail([void Function(GoalDetailBuilder)? updates]) =>
      (GoalDetailBuilder()..update(updates))._build();

  _$GoalDetail._({required this.contributions, required this.goal}) : super._();
  @override
  GoalDetail rebuild(void Function(GoalDetailBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GoalDetailBuilder toBuilder() => GoalDetailBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GoalDetail &&
        contributions == other.contributions &&
        goal == other.goal;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, contributions.hashCode);
    _$hash = $jc(_$hash, goal.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GoalDetail')
          ..add('contributions', contributions)
          ..add('goal', goal))
        .toString();
  }
}

class GoalDetailBuilder implements Builder<GoalDetail, GoalDetailBuilder> {
  _$GoalDetail? _$v;

  ListBuilder<GoalContribution>? _contributions;
  ListBuilder<GoalContribution> get contributions =>
      _$this._contributions ??= ListBuilder<GoalContribution>();
  set contributions(ListBuilder<GoalContribution>? contributions) =>
      _$this._contributions = contributions;

  GoalBuilder? _goal;
  GoalBuilder get goal => _$this._goal ??= GoalBuilder();
  set goal(GoalBuilder? goal) => _$this._goal = goal;

  GoalDetailBuilder() {
    GoalDetail._defaults(this);
  }

  GoalDetailBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _contributions = $v.contributions.toBuilder();
      _goal = $v.goal.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GoalDetail other) {
    _$v = other as _$GoalDetail;
  }

  @override
  void update(void Function(GoalDetailBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GoalDetail build() => _build();

  _$GoalDetail _build() {
    _$GoalDetail _$result;
    try {
      _$result = _$v ??
          _$GoalDetail._(
            contributions: contributions.build(),
            goal: goal.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'contributions';
        contributions.build();
        _$failedField = 'goal';
        goal.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'GoalDetail', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
