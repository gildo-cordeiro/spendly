// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mood_criteria.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MoodCriteria extends MoodCriteria {
  @override
  final int goalToleranceBasisPoints;
  @override
  final int healthyBasisPoints;
  @override
  final int nearLimitBasisPoints;

  factory _$MoodCriteria([void Function(MoodCriteriaBuilder)? updates]) =>
      (MoodCriteriaBuilder()..update(updates))._build();

  _$MoodCriteria._(
      {required this.goalToleranceBasisPoints,
      required this.healthyBasisPoints,
      required this.nearLimitBasisPoints})
      : super._();
  @override
  MoodCriteria rebuild(void Function(MoodCriteriaBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MoodCriteriaBuilder toBuilder() => MoodCriteriaBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MoodCriteria &&
        goalToleranceBasisPoints == other.goalToleranceBasisPoints &&
        healthyBasisPoints == other.healthyBasisPoints &&
        nearLimitBasisPoints == other.nearLimitBasisPoints;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, goalToleranceBasisPoints.hashCode);
    _$hash = $jc(_$hash, healthyBasisPoints.hashCode);
    _$hash = $jc(_$hash, nearLimitBasisPoints.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MoodCriteria')
          ..add('goalToleranceBasisPoints', goalToleranceBasisPoints)
          ..add('healthyBasisPoints', healthyBasisPoints)
          ..add('nearLimitBasisPoints', nearLimitBasisPoints))
        .toString();
  }
}

class MoodCriteriaBuilder
    implements Builder<MoodCriteria, MoodCriteriaBuilder> {
  _$MoodCriteria? _$v;

  int? _goalToleranceBasisPoints;
  int? get goalToleranceBasisPoints => _$this._goalToleranceBasisPoints;
  set goalToleranceBasisPoints(int? goalToleranceBasisPoints) =>
      _$this._goalToleranceBasisPoints = goalToleranceBasisPoints;

  int? _healthyBasisPoints;
  int? get healthyBasisPoints => _$this._healthyBasisPoints;
  set healthyBasisPoints(int? healthyBasisPoints) =>
      _$this._healthyBasisPoints = healthyBasisPoints;

  int? _nearLimitBasisPoints;
  int? get nearLimitBasisPoints => _$this._nearLimitBasisPoints;
  set nearLimitBasisPoints(int? nearLimitBasisPoints) =>
      _$this._nearLimitBasisPoints = nearLimitBasisPoints;

  MoodCriteriaBuilder() {
    MoodCriteria._defaults(this);
  }

  MoodCriteriaBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _goalToleranceBasisPoints = $v.goalToleranceBasisPoints;
      _healthyBasisPoints = $v.healthyBasisPoints;
      _nearLimitBasisPoints = $v.nearLimitBasisPoints;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MoodCriteria other) {
    _$v = other as _$MoodCriteria;
  }

  @override
  void update(void Function(MoodCriteriaBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MoodCriteria build() => _build();

  _$MoodCriteria _build() {
    final _$result = _$v ??
        _$MoodCriteria._(
          goalToleranceBasisPoints: BuiltValueNullFieldError.checkNotNull(
              goalToleranceBasisPoints,
              r'MoodCriteria',
              'goalToleranceBasisPoints'),
          healthyBasisPoints: BuiltValueNullFieldError.checkNotNull(
              healthyBasisPoints, r'MoodCriteria', 'healthyBasisPoints'),
          nearLimitBasisPoints: BuiltValueNullFieldError.checkNotNull(
              nearLimitBasisPoints, r'MoodCriteria', 'nearLimitBasisPoints'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
