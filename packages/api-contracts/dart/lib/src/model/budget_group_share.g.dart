// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_group_share.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const BudgetGroupShareBudgetGroupEnum _$budgetGroupShareBudgetGroupEnum_NEEDS =
    const BudgetGroupShareBudgetGroupEnum._('NEEDS');
const BudgetGroupShareBudgetGroupEnum _$budgetGroupShareBudgetGroupEnum_WANTS =
    const BudgetGroupShareBudgetGroupEnum._('WANTS');
const BudgetGroupShareBudgetGroupEnum
    _$budgetGroupShareBudgetGroupEnum_SAVINGS =
    const BudgetGroupShareBudgetGroupEnum._('SAVINGS');
const BudgetGroupShareBudgetGroupEnum
    _$budgetGroupShareBudgetGroupEnum_UNCLASSIFIED =
    const BudgetGroupShareBudgetGroupEnum._('UNCLASSIFIED');

BudgetGroupShareBudgetGroupEnum _$budgetGroupShareBudgetGroupEnumValueOf(
    String name) {
  switch (name) {
    case 'NEEDS':
      return _$budgetGroupShareBudgetGroupEnum_NEEDS;
    case 'WANTS':
      return _$budgetGroupShareBudgetGroupEnum_WANTS;
    case 'SAVINGS':
      return _$budgetGroupShareBudgetGroupEnum_SAVINGS;
    case 'UNCLASSIFIED':
      return _$budgetGroupShareBudgetGroupEnum_UNCLASSIFIED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<BudgetGroupShareBudgetGroupEnum>
    _$budgetGroupShareBudgetGroupEnumValues = BuiltSet<
        BudgetGroupShareBudgetGroupEnum>(const <BudgetGroupShareBudgetGroupEnum>[
  _$budgetGroupShareBudgetGroupEnum_NEEDS,
  _$budgetGroupShareBudgetGroupEnum_WANTS,
  _$budgetGroupShareBudgetGroupEnum_SAVINGS,
  _$budgetGroupShareBudgetGroupEnum_UNCLASSIFIED,
]);

Serializer<BudgetGroupShareBudgetGroupEnum>
    _$budgetGroupShareBudgetGroupEnumSerializer =
    _$BudgetGroupShareBudgetGroupEnumSerializer();

class _$BudgetGroupShareBudgetGroupEnumSerializer
    implements PrimitiveSerializer<BudgetGroupShareBudgetGroupEnum> {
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
  final Iterable<Type> types = const <Type>[BudgetGroupShareBudgetGroupEnum];
  @override
  final String wireName = 'BudgetGroupShareBudgetGroupEnum';

  @override
  Object serialize(
          Serializers serializers, BudgetGroupShareBudgetGroupEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  BudgetGroupShareBudgetGroupEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      BudgetGroupShareBudgetGroupEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$BudgetGroupShare extends BudgetGroupShare {
  @override
  final BudgetGroupShareBudgetGroupEnum budgetGroup;
  @override
  final int shareBasisPoints;
  @override
  final int totalCents;

  factory _$BudgetGroupShare(
          [void Function(BudgetGroupShareBuilder)? updates]) =>
      (BudgetGroupShareBuilder()..update(updates))._build();

  _$BudgetGroupShare._(
      {required this.budgetGroup,
      required this.shareBasisPoints,
      required this.totalCents})
      : super._();
  @override
  BudgetGroupShare rebuild(void Function(BudgetGroupShareBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BudgetGroupShareBuilder toBuilder() =>
      BudgetGroupShareBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BudgetGroupShare &&
        budgetGroup == other.budgetGroup &&
        shareBasisPoints == other.shareBasisPoints &&
        totalCents == other.totalCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, budgetGroup.hashCode);
    _$hash = $jc(_$hash, shareBasisPoints.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BudgetGroupShare')
          ..add('budgetGroup', budgetGroup)
          ..add('shareBasisPoints', shareBasisPoints)
          ..add('totalCents', totalCents))
        .toString();
  }
}

class BudgetGroupShareBuilder
    implements Builder<BudgetGroupShare, BudgetGroupShareBuilder> {
  _$BudgetGroupShare? _$v;

  BudgetGroupShareBudgetGroupEnum? _budgetGroup;
  BudgetGroupShareBudgetGroupEnum? get budgetGroup => _$this._budgetGroup;
  set budgetGroup(BudgetGroupShareBudgetGroupEnum? budgetGroup) =>
      _$this._budgetGroup = budgetGroup;

  int? _shareBasisPoints;
  int? get shareBasisPoints => _$this._shareBasisPoints;
  set shareBasisPoints(int? shareBasisPoints) =>
      _$this._shareBasisPoints = shareBasisPoints;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  BudgetGroupShareBuilder() {
    BudgetGroupShare._defaults(this);
  }

  BudgetGroupShareBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _budgetGroup = $v.budgetGroup;
      _shareBasisPoints = $v.shareBasisPoints;
      _totalCents = $v.totalCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BudgetGroupShare other) {
    _$v = other as _$BudgetGroupShare;
  }

  @override
  void update(void Function(BudgetGroupShareBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BudgetGroupShare build() => _build();

  _$BudgetGroupShare _build() {
    final _$result = _$v ??
        _$BudgetGroupShare._(
          budgetGroup: BuiltValueNullFieldError.checkNotNull(
              budgetGroup, r'BudgetGroupShare', 'budgetGroup'),
          shareBasisPoints: BuiltValueNullFieldError.checkNotNull(
              shareBasisPoints, r'BudgetGroupShare', 'shareBasisPoints'),
          totalCents: BuiltValueNullFieldError.checkNotNull(
              totalCents, r'BudgetGroupShare', 'totalCents'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
