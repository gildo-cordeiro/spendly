// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mascot_preference.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MascotPreferenceCharacterEnum _$mascotPreferenceCharacterEnum_PENNY =
    const MascotPreferenceCharacterEnum._('PENNY');
const MascotPreferenceCharacterEnum _$mascotPreferenceCharacterEnum_MAX =
    const MascotPreferenceCharacterEnum._('MAX');

MascotPreferenceCharacterEnum _$mascotPreferenceCharacterEnumValueOf(
    String name) {
  switch (name) {
    case 'PENNY':
      return _$mascotPreferenceCharacterEnum_PENNY;
    case 'MAX':
      return _$mascotPreferenceCharacterEnum_MAX;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MascotPreferenceCharacterEnum>
    _$mascotPreferenceCharacterEnumValues = BuiltSet<
        MascotPreferenceCharacterEnum>(const <MascotPreferenceCharacterEnum>[
  _$mascotPreferenceCharacterEnum_PENNY,
  _$mascotPreferenceCharacterEnum_MAX,
]);

Serializer<MascotPreferenceCharacterEnum>
    _$mascotPreferenceCharacterEnumSerializer =
    _$MascotPreferenceCharacterEnumSerializer();

class _$MascotPreferenceCharacterEnumSerializer
    implements PrimitiveSerializer<MascotPreferenceCharacterEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PENNY': 'PENNY',
    'MAX': 'MAX',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PENNY': 'PENNY',
    'MAX': 'MAX',
  };

  @override
  final Iterable<Type> types = const <Type>[MascotPreferenceCharacterEnum];
  @override
  final String wireName = 'MascotPreferenceCharacterEnum';

  @override
  Object serialize(
          Serializers serializers, MascotPreferenceCharacterEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MascotPreferenceCharacterEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MascotPreferenceCharacterEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MascotPreference extends MascotPreference {
  @override
  final MascotPreferenceCharacterEnum character;
  @override
  final String color;

  factory _$MascotPreference(
          [void Function(MascotPreferenceBuilder)? updates]) =>
      (MascotPreferenceBuilder()..update(updates))._build();

  _$MascotPreference._({required this.character, required this.color})
      : super._();
  @override
  MascotPreference rebuild(void Function(MascotPreferenceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MascotPreferenceBuilder toBuilder() =>
      MascotPreferenceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MascotPreference &&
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
    return (newBuiltValueToStringHelper(r'MascotPreference')
          ..add('character', character)
          ..add('color', color))
        .toString();
  }
}

class MascotPreferenceBuilder
    implements Builder<MascotPreference, MascotPreferenceBuilder> {
  _$MascotPreference? _$v;

  MascotPreferenceCharacterEnum? _character;
  MascotPreferenceCharacterEnum? get character => _$this._character;
  set character(MascotPreferenceCharacterEnum? character) =>
      _$this._character = character;

  String? _color;
  String? get color => _$this._color;
  set color(String? color) => _$this._color = color;

  MascotPreferenceBuilder() {
    MascotPreference._defaults(this);
  }

  MascotPreferenceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _character = $v.character;
      _color = $v.color;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MascotPreference other) {
    _$v = other as _$MascotPreference;
  }

  @override
  void update(void Function(MascotPreferenceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MascotPreference build() => _build();

  _$MascotPreference _build() {
    final _$result = _$v ??
        _$MascotPreference._(
          character: BuiltValueNullFieldError.checkNotNull(
              character, r'MascotPreference', 'character'),
          color: BuiltValueNullFieldError.checkNotNull(
              color, r'MascotPreference', 'color'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
