// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'move_expense_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MoveExpenseRequestTargetProfileEnum
    _$moveExpenseRequestTargetProfileEnum_PERSONAL =
    const MoveExpenseRequestTargetProfileEnum._('PERSONAL');
const MoveExpenseRequestTargetProfileEnum
    _$moveExpenseRequestTargetProfileEnum_COUPLE =
    const MoveExpenseRequestTargetProfileEnum._('COUPLE');

MoveExpenseRequestTargetProfileEnum
    _$moveExpenseRequestTargetProfileEnumValueOf(String name) {
  switch (name) {
    case 'PERSONAL':
      return _$moveExpenseRequestTargetProfileEnum_PERSONAL;
    case 'COUPLE':
      return _$moveExpenseRequestTargetProfileEnum_COUPLE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MoveExpenseRequestTargetProfileEnum>
    _$moveExpenseRequestTargetProfileEnumValues = BuiltSet<
        MoveExpenseRequestTargetProfileEnum>(const <MoveExpenseRequestTargetProfileEnum>[
  _$moveExpenseRequestTargetProfileEnum_PERSONAL,
  _$moveExpenseRequestTargetProfileEnum_COUPLE,
]);

Serializer<MoveExpenseRequestTargetProfileEnum>
    _$moveExpenseRequestTargetProfileEnumSerializer =
    _$MoveExpenseRequestTargetProfileEnumSerializer();

class _$MoveExpenseRequestTargetProfileEnumSerializer
    implements PrimitiveSerializer<MoveExpenseRequestTargetProfileEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PERSONAL': 'PERSONAL',
    'COUPLE': 'COUPLE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PERSONAL': 'PERSONAL',
    'COUPLE': 'COUPLE',
  };

  @override
  final Iterable<Type> types = const <Type>[
    MoveExpenseRequestTargetProfileEnum
  ];
  @override
  final String wireName = 'MoveExpenseRequestTargetProfileEnum';

  @override
  Object serialize(
          Serializers serializers, MoveExpenseRequestTargetProfileEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MoveExpenseRequestTargetProfileEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MoveExpenseRequestTargetProfileEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MoveExpenseRequest extends MoveExpenseRequest {
  @override
  final String? cardId;
  @override
  final String? categoryId;
  @override
  final MoveExpenseRequestTargetProfileEnum targetProfile;

  factory _$MoveExpenseRequest(
          [void Function(MoveExpenseRequestBuilder)? updates]) =>
      (MoveExpenseRequestBuilder()..update(updates))._build();

  _$MoveExpenseRequest._(
      {this.cardId, this.categoryId, required this.targetProfile})
      : super._();
  @override
  MoveExpenseRequest rebuild(
          void Function(MoveExpenseRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MoveExpenseRequestBuilder toBuilder() =>
      MoveExpenseRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MoveExpenseRequest &&
        cardId == other.cardId &&
        categoryId == other.categoryId &&
        targetProfile == other.targetProfile;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, cardId.hashCode);
    _$hash = $jc(_$hash, categoryId.hashCode);
    _$hash = $jc(_$hash, targetProfile.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MoveExpenseRequest')
          ..add('cardId', cardId)
          ..add('categoryId', categoryId)
          ..add('targetProfile', targetProfile))
        .toString();
  }
}

class MoveExpenseRequestBuilder
    implements Builder<MoveExpenseRequest, MoveExpenseRequestBuilder> {
  _$MoveExpenseRequest? _$v;

  String? _cardId;
  String? get cardId => _$this._cardId;
  set cardId(String? cardId) => _$this._cardId = cardId;

  String? _categoryId;
  String? get categoryId => _$this._categoryId;
  set categoryId(String? categoryId) => _$this._categoryId = categoryId;

  MoveExpenseRequestTargetProfileEnum? _targetProfile;
  MoveExpenseRequestTargetProfileEnum? get targetProfile =>
      _$this._targetProfile;
  set targetProfile(MoveExpenseRequestTargetProfileEnum? targetProfile) =>
      _$this._targetProfile = targetProfile;

  MoveExpenseRequestBuilder() {
    MoveExpenseRequest._defaults(this);
  }

  MoveExpenseRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _cardId = $v.cardId;
      _categoryId = $v.categoryId;
      _targetProfile = $v.targetProfile;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MoveExpenseRequest other) {
    _$v = other as _$MoveExpenseRequest;
  }

  @override
  void update(void Function(MoveExpenseRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MoveExpenseRequest build() => _build();

  _$MoveExpenseRequest _build() {
    final _$result = _$v ??
        _$MoveExpenseRequest._(
          cardId: cardId,
          categoryId: categoryId,
          targetProfile: BuiltValueNullFieldError.checkNotNull(
              targetProfile, r'MoveExpenseRequest', 'targetProfile'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
