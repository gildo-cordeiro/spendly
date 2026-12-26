// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contribution_kind_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ContributionKindRequestKindEnum
    _$contributionKindRequestKindEnum_DEPOSIT =
    const ContributionKindRequestKindEnum._('DEPOSIT');
const ContributionKindRequestKindEnum
    _$contributionKindRequestKindEnum_WITHDRAWAL =
    const ContributionKindRequestKindEnum._('WITHDRAWAL');
const ContributionKindRequestKindEnum _$contributionKindRequestKindEnum_YIELD =
    const ContributionKindRequestKindEnum._('YIELD');

ContributionKindRequestKindEnum _$contributionKindRequestKindEnumValueOf(
    String name) {
  switch (name) {
    case 'DEPOSIT':
      return _$contributionKindRequestKindEnum_DEPOSIT;
    case 'WITHDRAWAL':
      return _$contributionKindRequestKindEnum_WITHDRAWAL;
    case 'YIELD':
      return _$contributionKindRequestKindEnum_YIELD;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ContributionKindRequestKindEnum>
    _$contributionKindRequestKindEnumValues = BuiltSet<
        ContributionKindRequestKindEnum>(const <ContributionKindRequestKindEnum>[
  _$contributionKindRequestKindEnum_DEPOSIT,
  _$contributionKindRequestKindEnum_WITHDRAWAL,
  _$contributionKindRequestKindEnum_YIELD,
]);

Serializer<ContributionKindRequestKindEnum>
    _$contributionKindRequestKindEnumSerializer =
    _$ContributionKindRequestKindEnumSerializer();

class _$ContributionKindRequestKindEnumSerializer
    implements PrimitiveSerializer<ContributionKindRequestKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'DEPOSIT': 'DEPOSIT',
    'WITHDRAWAL': 'WITHDRAWAL',
    'YIELD': 'YIELD',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'DEPOSIT': 'DEPOSIT',
    'WITHDRAWAL': 'WITHDRAWAL',
    'YIELD': 'YIELD',
  };

  @override
  final Iterable<Type> types = const <Type>[ContributionKindRequestKindEnum];
  @override
  final String wireName = 'ContributionKindRequestKindEnum';

  @override
  Object serialize(
          Serializers serializers, ContributionKindRequestKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ContributionKindRequestKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ContributionKindRequestKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ContributionKindRequest extends ContributionKindRequest {
  @override
  final ContributionKindRequestKindEnum kind;

  factory _$ContributionKindRequest(
          [void Function(ContributionKindRequestBuilder)? updates]) =>
      (ContributionKindRequestBuilder()..update(updates))._build();

  _$ContributionKindRequest._({required this.kind}) : super._();
  @override
  ContributionKindRequest rebuild(
          void Function(ContributionKindRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ContributionKindRequestBuilder toBuilder() =>
      ContributionKindRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ContributionKindRequest && kind == other.kind;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ContributionKindRequest')
          ..add('kind', kind))
        .toString();
  }
}

class ContributionKindRequestBuilder
    implements
        Builder<ContributionKindRequest, ContributionKindRequestBuilder> {
  _$ContributionKindRequest? _$v;

  ContributionKindRequestKindEnum? _kind;
  ContributionKindRequestKindEnum? get kind => _$this._kind;
  set kind(ContributionKindRequestKindEnum? kind) => _$this._kind = kind;

  ContributionKindRequestBuilder() {
    ContributionKindRequest._defaults(this);
  }

  ContributionKindRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ContributionKindRequest other) {
    _$v = other as _$ContributionKindRequest;
  }

  @override
  void update(void Function(ContributionKindRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ContributionKindRequest build() => _build();

  _$ContributionKindRequest _build() {
    final _$result = _$v ??
        _$ContributionKindRequest._(
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'ContributionKindRequest', 'kind'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
