// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mood_reason.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MoodReasonCodeEnum _$moodReasonCodeEnum_NO_DATA =
    const MoodReasonCodeEnum._('NO_DATA');
const MoodReasonCodeEnum _$moodReasonCodeEnum_ON_TRACK =
    const MoodReasonCodeEnum._('ON_TRACK');
const MoodReasonCodeEnum _$moodReasonCodeEnum_BUDGET_NEAR_LIMIT =
    const MoodReasonCodeEnum._('BUDGET_NEAR_LIMIT');
const MoodReasonCodeEnum _$moodReasonCodeEnum_BUDGET_EXCEEDED =
    const MoodReasonCodeEnum._('BUDGET_EXCEEDED');
const MoodReasonCodeEnum _$moodReasonCodeEnum_PLAN_GROUP_NEAR_LIMIT =
    const MoodReasonCodeEnum._('PLAN_GROUP_NEAR_LIMIT');
const MoodReasonCodeEnum _$moodReasonCodeEnum_PLAN_GROUP_EXCEEDED =
    const MoodReasonCodeEnum._('PLAN_GROUP_EXCEEDED');
const MoodReasonCodeEnum _$moodReasonCodeEnum_INCOME_NEAR_LIMIT =
    const MoodReasonCodeEnum._('INCOME_NEAR_LIMIT');
const MoodReasonCodeEnum _$moodReasonCodeEnum_INCOME_EXCEEDED =
    const MoodReasonCodeEnum._('INCOME_EXCEEDED');
const MoodReasonCodeEnum _$moodReasonCodeEnum_GOAL_BEHIND_SCHEDULE =
    const MoodReasonCodeEnum._('GOAL_BEHIND_SCHEDULE');
const MoodReasonCodeEnum _$moodReasonCodeEnum_GOAL_OVERDUE =
    const MoodReasonCodeEnum._('GOAL_OVERDUE');

MoodReasonCodeEnum _$moodReasonCodeEnumValueOf(String name) {
  switch (name) {
    case 'NO_DATA':
      return _$moodReasonCodeEnum_NO_DATA;
    case 'ON_TRACK':
      return _$moodReasonCodeEnum_ON_TRACK;
    case 'BUDGET_NEAR_LIMIT':
      return _$moodReasonCodeEnum_BUDGET_NEAR_LIMIT;
    case 'BUDGET_EXCEEDED':
      return _$moodReasonCodeEnum_BUDGET_EXCEEDED;
    case 'PLAN_GROUP_NEAR_LIMIT':
      return _$moodReasonCodeEnum_PLAN_GROUP_NEAR_LIMIT;
    case 'PLAN_GROUP_EXCEEDED':
      return _$moodReasonCodeEnum_PLAN_GROUP_EXCEEDED;
    case 'INCOME_NEAR_LIMIT':
      return _$moodReasonCodeEnum_INCOME_NEAR_LIMIT;
    case 'INCOME_EXCEEDED':
      return _$moodReasonCodeEnum_INCOME_EXCEEDED;
    case 'GOAL_BEHIND_SCHEDULE':
      return _$moodReasonCodeEnum_GOAL_BEHIND_SCHEDULE;
    case 'GOAL_OVERDUE':
      return _$moodReasonCodeEnum_GOAL_OVERDUE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MoodReasonCodeEnum> _$moodReasonCodeEnumValues =
    BuiltSet<MoodReasonCodeEnum>(const <MoodReasonCodeEnum>[
  _$moodReasonCodeEnum_NO_DATA,
  _$moodReasonCodeEnum_ON_TRACK,
  _$moodReasonCodeEnum_BUDGET_NEAR_LIMIT,
  _$moodReasonCodeEnum_BUDGET_EXCEEDED,
  _$moodReasonCodeEnum_PLAN_GROUP_NEAR_LIMIT,
  _$moodReasonCodeEnum_PLAN_GROUP_EXCEEDED,
  _$moodReasonCodeEnum_INCOME_NEAR_LIMIT,
  _$moodReasonCodeEnum_INCOME_EXCEEDED,
  _$moodReasonCodeEnum_GOAL_BEHIND_SCHEDULE,
  _$moodReasonCodeEnum_GOAL_OVERDUE,
]);

Serializer<MoodReasonCodeEnum> _$moodReasonCodeEnumSerializer =
    _$MoodReasonCodeEnumSerializer();

class _$MoodReasonCodeEnumSerializer
    implements PrimitiveSerializer<MoodReasonCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'NO_DATA': 'NO_DATA',
    'ON_TRACK': 'ON_TRACK',
    'BUDGET_NEAR_LIMIT': 'BUDGET_NEAR_LIMIT',
    'BUDGET_EXCEEDED': 'BUDGET_EXCEEDED',
    'PLAN_GROUP_NEAR_LIMIT': 'PLAN_GROUP_NEAR_LIMIT',
    'PLAN_GROUP_EXCEEDED': 'PLAN_GROUP_EXCEEDED',
    'INCOME_NEAR_LIMIT': 'INCOME_NEAR_LIMIT',
    'INCOME_EXCEEDED': 'INCOME_EXCEEDED',
    'GOAL_BEHIND_SCHEDULE': 'GOAL_BEHIND_SCHEDULE',
    'GOAL_OVERDUE': 'GOAL_OVERDUE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'NO_DATA': 'NO_DATA',
    'ON_TRACK': 'ON_TRACK',
    'BUDGET_NEAR_LIMIT': 'BUDGET_NEAR_LIMIT',
    'BUDGET_EXCEEDED': 'BUDGET_EXCEEDED',
    'PLAN_GROUP_NEAR_LIMIT': 'PLAN_GROUP_NEAR_LIMIT',
    'PLAN_GROUP_EXCEEDED': 'PLAN_GROUP_EXCEEDED',
    'INCOME_NEAR_LIMIT': 'INCOME_NEAR_LIMIT',
    'INCOME_EXCEEDED': 'INCOME_EXCEEDED',
    'GOAL_BEHIND_SCHEDULE': 'GOAL_BEHIND_SCHEDULE',
    'GOAL_OVERDUE': 'GOAL_OVERDUE',
  };

  @override
  final Iterable<Type> types = const <Type>[MoodReasonCodeEnum];
  @override
  final String wireName = 'MoodReasonCodeEnum';

  @override
  Object serialize(Serializers serializers, MoodReasonCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MoodReasonCodeEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MoodReasonCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MoodReason extends MoodReason {
  @override
  final MoodReasonCodeEnum code;
  @override
  final String message;
  @override
  final int? usedBasisPoints;

  factory _$MoodReason([void Function(MoodReasonBuilder)? updates]) =>
      (MoodReasonBuilder()..update(updates))._build();

  _$MoodReason._(
      {required this.code, required this.message, this.usedBasisPoints})
      : super._();
  @override
  MoodReason rebuild(void Function(MoodReasonBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MoodReasonBuilder toBuilder() => MoodReasonBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MoodReason &&
        code == other.code &&
        message == other.message &&
        usedBasisPoints == other.usedBasisPoints;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jc(_$hash, usedBasisPoints.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MoodReason')
          ..add('code', code)
          ..add('message', message)
          ..add('usedBasisPoints', usedBasisPoints))
        .toString();
  }
}

class MoodReasonBuilder implements Builder<MoodReason, MoodReasonBuilder> {
  _$MoodReason? _$v;

  MoodReasonCodeEnum? _code;
  MoodReasonCodeEnum? get code => _$this._code;
  set code(MoodReasonCodeEnum? code) => _$this._code = code;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  int? _usedBasisPoints;
  int? get usedBasisPoints => _$this._usedBasisPoints;
  set usedBasisPoints(int? usedBasisPoints) =>
      _$this._usedBasisPoints = usedBasisPoints;

  MoodReasonBuilder() {
    MoodReason._defaults(this);
  }

  MoodReasonBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _usedBasisPoints = $v.usedBasisPoints;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MoodReason other) {
    _$v = other as _$MoodReason;
  }

  @override
  void update(void Function(MoodReasonBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MoodReason build() => _build();

  _$MoodReason _build() {
    final _$result = _$v ??
        _$MoodReason._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'MoodReason', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'MoodReason', 'message'),
          usedBasisPoints: usedBasisPoints,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
