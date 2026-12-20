// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mascot_preference_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MascotPreferenceRequestCharacterEnum
    _$mascotPreferenceRequestCharacterEnum_PENNY =
    const MascotPreferenceRequestCharacterEnum._('PENNY');
const MascotPreferenceRequestCharacterEnum
    _$mascotPreferenceRequestCharacterEnum_MAX =
    const MascotPreferenceRequestCharacterEnum._('MAX');

MascotPreferenceRequestCharacterEnum
    _$mascotPreferenceRequestCharacterEnumValueOf(String name) {
  switch (name) {
    case 'PENNY':
      return _$mascotPreferenceRequestCharacterEnum_PENNY;
    case 'MAX':
      return _$mascotPreferenceRequestCharacterEnum_MAX;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MascotPreferenceRequestCharacterEnum>
    _$mascotPreferenceRequestCharacterEnumValues = BuiltSet<
        MascotPreferenceRequestCharacterEnum>(const <MascotPreferenceRequestCharacterEnum>[
  _$mascotPreferenceRequestCharacterEnum_PENNY,
  _$mascotPreferenceRequestCharacterEnum_MAX,
]);

Serializer<MascotPreferenceRequestCharacterEnum>
    _$mascotPreferenceRequestCharacterEnumSerializer =
    _$MascotPreferenceRequestCharacterEnumSerializer();

class _$MascotPreferenceRequestCharacterEnumSerializer
    implements PrimitiveSerializer<MascotPreferenceRequestCharacterEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PENNY': 'PENNY',
    'MAX': 'MAX',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PENNY': 'PENNY',
    'MAX': 'MAX',
  };

  @override
  final Iterable<Type> types = const <Type>[
    MascotPreferenceRequestCharacterEnum
  ];
  @override
  final String wireName = 'MascotPreferenceRequestCharacterEnum';

  @override
  Object serialize(
          Serializers serializers, MascotPreferenceRequestCharacterEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MascotPreferenceRequestCharacterEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MascotPreferenceRequestCharacterEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MascotPreferenceRequest extends MascotPreferenceRequest {
  @override
  final MascotPreferenceRequestCharacterEnum character;
  @override
  final String color;

  factory _$MascotPreferenceRequest(
          [void Function(MascotPreferenceRequestBuilder)? updates]) =>
      (MascotPreferenceRequestBuilder()..update(updates))._build();

  _$MascotPreferenceRequest._({required this.character, required this.color})
      : super._();
  @override
  MascotPreferenceRequest rebuild(
          void Function(MascotPreferenceRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MascotPreferenceRequestBuilder toBuilder() =>
      MascotPreferenceRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MascotPreferenceRequest &&
        character == other.character &&
        color == other.color;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, character.hashCode);
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MascotPreferenceRequest')
          ..add('character', character)
          ..add('color', color))
        .toString();
  }
}

class MascotPreferenceRequestBuilder
    implements
        Builder<MascotPreferenceRequest, MascotPreferenceRequestBuilder> {
  _$MascotPreferenceRequest? _$v;

  MascotPreferenceRequestCharacterEnum? _character;
  MascotPreferenceRequestCharacterEnum? get character => _$this._character;
  set character(MascotPreferenceRequestCharacterEnum? character) =>
      _$this._character = character;

  String? _color;
  String? get color => _$this._color;
  set color(String? color) => _$this._color = color;

  MascotPreferenceRequestBuilder() {
    MascotPreferenceRequest._defaults(this);
  }

  MascotPreferenceRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _character = $v.character;
      _color = $v.color;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MascotPreferenceRequest other) {
    _$v = other as _$MascotPreferenceRequest;
  }

  @override
  void update(void Function(MascotPreferenceRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MascotPreferenceRequest build() => _build();

  _$MascotPreferenceRequest _build() {
    final _$result = _$v ??
        _$MascotPreferenceRequest._(
          character: BuiltValueNullFieldError.checkNotNull(
              character, r'MascotPreferenceRequest', 'character'),
          color: BuiltValueNullFieldError.checkNotNull(
              color, r'MascotPreferenceRequest', 'color'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
