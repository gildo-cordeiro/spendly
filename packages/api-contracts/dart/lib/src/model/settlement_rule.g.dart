// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_rule.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SettlementRuleModeEnum _$settlementRuleModeEnum_EQUAL =
    const SettlementRuleModeEnum._('EQUAL');
const SettlementRuleModeEnum _$settlementRuleModeEnum_INCOME =
    const SettlementRuleModeEnum._('INCOME');
const SettlementRuleModeEnum _$settlementRuleModeEnum_CUSTOM =
    const SettlementRuleModeEnum._('CUSTOM');

SettlementRuleModeEnum _$settlementRuleModeEnumValueOf(String name) {
  switch (name) {
    case 'EQUAL':
      return _$settlementRuleModeEnum_EQUAL;
    case 'INCOME':
      return _$settlementRuleModeEnum_INCOME;
    case 'CUSTOM':
      return _$settlementRuleModeEnum_CUSTOM;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SettlementRuleModeEnum> _$settlementRuleModeEnumValues =
    BuiltSet<SettlementRuleModeEnum>(const <SettlementRuleModeEnum>[
  _$settlementRuleModeEnum_EQUAL,
  _$settlementRuleModeEnum_INCOME,
  _$settlementRuleModeEnum_CUSTOM,
]);

Serializer<SettlementRuleModeEnum> _$settlementRuleModeEnumSerializer =
    _$SettlementRuleModeEnumSerializer();

class _$SettlementRuleModeEnumSerializer
    implements PrimitiveSerializer<SettlementRuleModeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'EQUAL': 'EQUAL',
    'INCOME': 'INCOME',
    'CUSTOM': 'CUSTOM',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'EQUAL': 'EQUAL',
    'INCOME': 'INCOME',
    'CUSTOM': 'CUSTOM',
  };

  @override
  final Iterable<Type> types = const <Type>[SettlementRuleModeEnum];
  @override
  final String wireName = 'SettlementRuleModeEnum';

  @override
  Object serialize(Serializers serializers, SettlementRuleModeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SettlementRuleModeEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SettlementRuleModeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SettlementRule extends SettlementRule {
  @override
  final int? customBasisPoints;
  @override
  final String? customUserId;
  @override
  final String? effectiveFrom;
  @override
  final SettlementRuleModeEnum mode;

  factory _$SettlementRule([void Function(SettlementRuleBuilder)? updates]) =>
      (SettlementRuleBuilder()..update(updates))._build();

  _$SettlementRule._(
      {this.customBasisPoints,
      this.customUserId,
      this.effectiveFrom,
      required this.mode})
      : super._();
  @override
  SettlementRule rebuild(void Function(SettlementRuleBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SettlementRuleBuilder toBuilder() => SettlementRuleBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SettlementRule &&
        customBasisPoints == other.customBasisPoints &&
        customUserId == other.customUserId &&
        effectiveFrom == other.effectiveFrom &&
        mode == other.mode;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, customBasisPoints.hashCode);
    _$hash = $jc(_$hash, customUserId.hashCode);
    _$hash = $jc(_$hash, effectiveFrom.hashCode);
    _$hash = $jc(_$hash, mode.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SettlementRule')
          ..add('customBasisPoints', customBasisPoints)
          ..add('customUserId', customUserId)
          ..add('effectiveFrom', effectiveFrom)
          ..add('mode', mode))
        .toString();
  }
}

class SettlementRuleBuilder
    implements Builder<SettlementRule, SettlementRuleBuilder> {
  _$SettlementRule? _$v;

  int? _customBasisPoints;
  int? get customBasisPoints => _$this._customBasisPoints;
  set customBasisPoints(int? customBasisPoints) =>
      _$this._customBasisPoints = customBasisPoints;

  String? _customUserId;
  String? get customUserId => _$this._customUserId;
  set customUserId(String? customUserId) => _$this._customUserId = customUserId;

  String? _effectiveFrom;
  String? get effectiveFrom => _$this._effectiveFrom;
  set effectiveFrom(String? effectiveFrom) =>
      _$this._effectiveFrom = effectiveFrom;

  SettlementRuleModeEnum? _mode;
  SettlementRuleModeEnum? get mode => _$this._mode;
  set mode(SettlementRuleModeEnum? mode) => _$this._mode = mode;

  SettlementRuleBuilder() {
    SettlementRule._defaults(this);
  }

  SettlementRuleBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _customBasisPoints = $v.customBasisPoints;
      _customUserId = $v.customUserId;
      _effectiveFrom = $v.effectiveFrom;
      _mode = $v.mode;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SettlementRule other) {
    _$v = other as _$SettlementRule;
  }

  @override
  void update(void Function(SettlementRuleBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SettlementRule build() => _build();

  _$SettlementRule _build() {
    final _$result = _$v ??
        _$SettlementRule._(
          customBasisPoints: customBasisPoints,
          customUserId: customUserId,
          effectiveFrom: effectiveFrom,
          mode: BuiltValueNullFieldError.checkNotNull(
              mode, r'SettlementRule', 'mode'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
