// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_split_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SettlementSplitRequestModeEnum _$settlementSplitRequestModeEnum_EQUAL =
    const SettlementSplitRequestModeEnum._('EQUAL');
const SettlementSplitRequestModeEnum _$settlementSplitRequestModeEnum_INCOME =
    const SettlementSplitRequestModeEnum._('INCOME');
const SettlementSplitRequestModeEnum _$settlementSplitRequestModeEnum_CUSTOM =
    const SettlementSplitRequestModeEnum._('CUSTOM');

SettlementSplitRequestModeEnum _$settlementSplitRequestModeEnumValueOf(
    String name) {
  switch (name) {
    case 'EQUAL':
      return _$settlementSplitRequestModeEnum_EQUAL;
    case 'INCOME':
      return _$settlementSplitRequestModeEnum_INCOME;
    case 'CUSTOM':
      return _$settlementSplitRequestModeEnum_CUSTOM;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SettlementSplitRequestModeEnum>
    _$settlementSplitRequestModeEnumValues = BuiltSet<
        SettlementSplitRequestModeEnum>(const <SettlementSplitRequestModeEnum>[
  _$settlementSplitRequestModeEnum_EQUAL,
  _$settlementSplitRequestModeEnum_INCOME,
  _$settlementSplitRequestModeEnum_CUSTOM,
]);

Serializer<SettlementSplitRequestModeEnum>
    _$settlementSplitRequestModeEnumSerializer =
    _$SettlementSplitRequestModeEnumSerializer();

class _$SettlementSplitRequestModeEnumSerializer
    implements PrimitiveSerializer<SettlementSplitRequestModeEnum> {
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
  final Iterable<Type> types = const <Type>[SettlementSplitRequestModeEnum];
  @override
  final String wireName = 'SettlementSplitRequestModeEnum';

  @override
  Object serialize(
          Serializers serializers, SettlementSplitRequestModeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SettlementSplitRequestModeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SettlementSplitRequestModeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SettlementSplitRequest extends SettlementSplitRequest {
  @override
  final int? customBasisPoints;
  @override
  final String? customUserId;
  @override
  final String effectiveFrom;
  @override
  final SettlementSplitRequestModeEnum mode;

  factory _$SettlementSplitRequest(
          [void Function(SettlementSplitRequestBuilder)? updates]) =>
      (SettlementSplitRequestBuilder()..update(updates))._build();

  _$SettlementSplitRequest._(
      {this.customBasisPoints,
      this.customUserId,
      required this.effectiveFrom,
      required this.mode})
      : super._();
  @override
  SettlementSplitRequest rebuild(
          void Function(SettlementSplitRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SettlementSplitRequestBuilder toBuilder() =>
      SettlementSplitRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SettlementSplitRequest &&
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
    return (newBuiltValueToStringHelper(r'SettlementSplitRequest')
          ..add('customBasisPoints', customBasisPoints)
          ..add('customUserId', customUserId)
          ..add('effectiveFrom', effectiveFrom)
          ..add('mode', mode))
        .toString();
  }
}

class SettlementSplitRequestBuilder
    implements Builder<SettlementSplitRequest, SettlementSplitRequestBuilder> {
  _$SettlementSplitRequest? _$v;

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

  SettlementSplitRequestModeEnum? _mode;
  SettlementSplitRequestModeEnum? get mode => _$this._mode;
  set mode(SettlementSplitRequestModeEnum? mode) => _$this._mode = mode;

  SettlementSplitRequestBuilder() {
    SettlementSplitRequest._defaults(this);
  }

  SettlementSplitRequestBuilder get _$this {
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
  void replace(SettlementSplitRequest other) {
    _$v = other as _$SettlementSplitRequest;
  }

  @override
  void update(void Function(SettlementSplitRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SettlementSplitRequest build() => _build();

  _$SettlementSplitRequest _build() {
    final _$result = _$v ??
        _$SettlementSplitRequest._(
          customBasisPoints: customBasisPoints,
          customUserId: customUserId,
          effectiveFrom: BuiltValueNullFieldError.checkNotNull(
              effectiveFrom, r'SettlementSplitRequest', 'effectiveFrom'),
          mode: BuiltValueNullFieldError.checkNotNull(
              mode, r'SettlementSplitRequest', 'mode'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
