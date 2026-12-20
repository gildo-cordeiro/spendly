// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_indicator.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const GroupIndicatorBudgetGroupEnum _$groupIndicatorBudgetGroupEnum_NEEDS =
    const GroupIndicatorBudgetGroupEnum._('NEEDS');
const GroupIndicatorBudgetGroupEnum _$groupIndicatorBudgetGroupEnum_WANTS =
    const GroupIndicatorBudgetGroupEnum._('WANTS');
const GroupIndicatorBudgetGroupEnum _$groupIndicatorBudgetGroupEnum_SAVINGS =
    const GroupIndicatorBudgetGroupEnum._('SAVINGS');
const GroupIndicatorBudgetGroupEnum
    _$groupIndicatorBudgetGroupEnum_UNCLASSIFIED =
    const GroupIndicatorBudgetGroupEnum._('UNCLASSIFIED');

GroupIndicatorBudgetGroupEnum _$groupIndicatorBudgetGroupEnumValueOf(
    String name) {
  switch (name) {
    case 'NEEDS':
      return _$groupIndicatorBudgetGroupEnum_NEEDS;
    case 'WANTS':
      return _$groupIndicatorBudgetGroupEnum_WANTS;
    case 'SAVINGS':
      return _$groupIndicatorBudgetGroupEnum_SAVINGS;
    case 'UNCLASSIFIED':
      return _$groupIndicatorBudgetGroupEnum_UNCLASSIFIED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<GroupIndicatorBudgetGroupEnum>
    _$groupIndicatorBudgetGroupEnumValues = BuiltSet<
        GroupIndicatorBudgetGroupEnum>(const <GroupIndicatorBudgetGroupEnum>[
  _$groupIndicatorBudgetGroupEnum_NEEDS,
  _$groupIndicatorBudgetGroupEnum_WANTS,
  _$groupIndicatorBudgetGroupEnum_SAVINGS,
  _$groupIndicatorBudgetGroupEnum_UNCLASSIFIED,
]);

const GroupIndicatorStatusEnum _$groupIndicatorStatusEnum_ON_TRACK =
    const GroupIndicatorStatusEnum._('ON_TRACK');
const GroupIndicatorStatusEnum _$groupIndicatorStatusEnum_NEAR_LIMIT =
    const GroupIndicatorStatusEnum._('NEAR_LIMIT');
const GroupIndicatorStatusEnum _$groupIndicatorStatusEnum_EXCEEDED =
    const GroupIndicatorStatusEnum._('EXCEEDED');

GroupIndicatorStatusEnum _$groupIndicatorStatusEnumValueOf(String name) {
  switch (name) {
    case 'ON_TRACK':
      return _$groupIndicatorStatusEnum_ON_TRACK;
    case 'NEAR_LIMIT':
      return _$groupIndicatorStatusEnum_NEAR_LIMIT;
    case 'EXCEEDED':
      return _$groupIndicatorStatusEnum_EXCEEDED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<GroupIndicatorStatusEnum> _$groupIndicatorStatusEnumValues =
    BuiltSet<GroupIndicatorStatusEnum>(const <GroupIndicatorStatusEnum>[
  _$groupIndicatorStatusEnum_ON_TRACK,
  _$groupIndicatorStatusEnum_NEAR_LIMIT,
  _$groupIndicatorStatusEnum_EXCEEDED,
]);

Serializer<GroupIndicatorBudgetGroupEnum>
    _$groupIndicatorBudgetGroupEnumSerializer =
    _$GroupIndicatorBudgetGroupEnumSerializer();
Serializer<GroupIndicatorStatusEnum> _$groupIndicatorStatusEnumSerializer =
    _$GroupIndicatorStatusEnumSerializer();

class _$GroupIndicatorBudgetGroupEnumSerializer
    implements PrimitiveSerializer<GroupIndicatorBudgetGroupEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'NEEDS': 'NEEDS',
    'WANTS': 'WANTS',
    'SAVINGS': 'SAVINGS',
    'UNCLASSIFIED': 'UNCLASSIFIED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'NEEDS': 'NEEDS',
    'WANTS': 'WANTS',
    'SAVINGS': 'SAVINGS',
    'UNCLASSIFIED': 'UNCLASSIFIED',
  };

  @override
  final Iterable<Type> types = const <Type>[GroupIndicatorBudgetGroupEnum];
  @override
  final String wireName = 'GroupIndicatorBudgetGroupEnum';

  @override
  Object serialize(
          Serializers serializers, GroupIndicatorBudgetGroupEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  GroupIndicatorBudgetGroupEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      GroupIndicatorBudgetGroupEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$GroupIndicatorStatusEnumSerializer
    implements PrimitiveSerializer<GroupIndicatorStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ON_TRACK': 'ON_TRACK',
    'NEAR_LIMIT': 'NEAR_LIMIT',
    'EXCEEDED': 'EXCEEDED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ON_TRACK': 'ON_TRACK',
    'NEAR_LIMIT': 'NEAR_LIMIT',
    'EXCEEDED': 'EXCEEDED',
  };

  @override
  final Iterable<Type> types = const <Type>[GroupIndicatorStatusEnum];
  @override
  final String wireName = 'GroupIndicatorStatusEnum';

  @override
  Object serialize(Serializers serializers, GroupIndicatorStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  GroupIndicatorStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      GroupIndicatorStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$GroupIndicator extends GroupIndicator {
  @override
  final int basisPoints;
  @override
  final GroupIndicatorBudgetGroupEnum budgetGroup;
  @override
  final int plannedCents;
  @override
  final int remainingCents;
  @override
  final GroupIndicatorStatusEnum status;
  @override
  final int usedBasisPoints;
  @override
  final int usedCents;

  factory _$GroupIndicator([void Function(GroupIndicatorBuilder)? updates]) =>
      (GroupIndicatorBuilder()..update(updates))._build();

  _$GroupIndicator._(
      {required this.basisPoints,
      required this.budgetGroup,
      required this.plannedCents,
      required this.remainingCents,
      required this.status,
      required this.usedBasisPoints,
      required this.usedCents})
      : super._();
  @override
  GroupIndicator rebuild(void Function(GroupIndicatorBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GroupIndicatorBuilder toBuilder() => GroupIndicatorBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GroupIndicator &&
        basisPoints == other.basisPoints &&
        budgetGroup == other.budgetGroup &&
        plannedCents == other.plannedCents &&
        remainingCents == other.remainingCents &&
        status == other.status &&
        usedBasisPoints == other.usedBasisPoints &&
        usedCents == other.usedCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, basisPoints.hashCode);
    _$hash = $jc(_$hash, budgetGroup.hashCode);
    _$hash = $jc(_$hash, plannedCents.hashCode);
    _$hash = $jc(_$hash, remainingCents.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, usedBasisPoints.hashCode);
    _$hash = $jc(_$hash, usedCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GroupIndicator')
          ..add('basisPoints', basisPoints)
          ..add('budgetGroup', budgetGroup)
          ..add('plannedCents', plannedCents)
          ..add('remainingCents', remainingCents)
          ..add('status', status)
          ..add('usedBasisPoints', usedBasisPoints)
          ..add('usedCents', usedCents))
        .toString();
  }
}

class GroupIndicatorBuilder
    implements Builder<GroupIndicator, GroupIndicatorBuilder> {
  _$GroupIndicator? _$v;

  int? _basisPoints;
  int? get basisPoints => _$this._basisPoints;
  set basisPoints(int? basisPoints) => _$this._basisPoints = basisPoints;

  GroupIndicatorBudgetGroupEnum? _budgetGroup;
  GroupIndicatorBudgetGroupEnum? get budgetGroup => _$this._budgetGroup;
  set budgetGroup(GroupIndicatorBudgetGroupEnum? budgetGroup) =>
      _$this._budgetGroup = budgetGroup;

  int? _plannedCents;
  int? get plannedCents => _$this._plannedCents;
  set plannedCents(int? plannedCents) => _$this._plannedCents = plannedCents;

  int? _remainingCents;
  int? get remainingCents => _$this._remainingCents;
  set remainingCents(int? remainingCents) =>
      _$this._remainingCents = remainingCents;

  GroupIndicatorStatusEnum? _status;
  GroupIndicatorStatusEnum? get status => _$this._status;
  set status(GroupIndicatorStatusEnum? status) => _$this._status = status;

  int? _usedBasisPoints;
  int? get usedBasisPoints => _$this._usedBasisPoints;
  set usedBasisPoints(int? usedBasisPoints) =>
      _$this._usedBasisPoints = usedBasisPoints;

  int? _usedCents;
  int? get usedCents => _$this._usedCents;
  set usedCents(int? usedCents) => _$this._usedCents = usedCents;

  GroupIndicatorBuilder() {
    GroupIndicator._defaults(this);
  }

  GroupIndicatorBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _basisPoints = $v.basisPoints;
      _budgetGroup = $v.budgetGroup;
      _plannedCents = $v.plannedCents;
      _remainingCents = $v.remainingCents;
      _status = $v.status;
      _usedBasisPoints = $v.usedBasisPoints;
      _usedCents = $v.usedCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GroupIndicator other) {
    _$v = other as _$GroupIndicator;
  }

  @override
  void update(void Function(GroupIndicatorBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GroupIndicator build() => _build();

  _$GroupIndicator _build() {
    final _$result = _$v ??
        _$GroupIndicator._(
          basisPoints: BuiltValueNullFieldError.checkNotNull(
              basisPoints, r'GroupIndicator', 'basisPoints'),
          budgetGroup: BuiltValueNullFieldError.checkNotNull(
              budgetGroup, r'GroupIndicator', 'budgetGroup'),
          plannedCents: BuiltValueNullFieldError.checkNotNull(
              plannedCents, r'GroupIndicator', 'plannedCents'),
          remainingCents: BuiltValueNullFieldError.checkNotNull(
              remainingCents, r'GroupIndicator', 'remainingCents'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'GroupIndicator', 'status'),
          usedBasisPoints: BuiltValueNullFieldError.checkNotNull(
              usedBasisPoints, r'GroupIndicator', 'usedBasisPoints'),
          usedCents: BuiltValueNullFieldError.checkNotNull(
              usedCents, r'GroupIndicator', 'usedCents'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
