// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_person.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SettlementPerson extends SettlementPerson {
  @override
  final String id;
  @override
  final String name;

  factory _$SettlementPerson(
          [void Function(SettlementPersonBuilder)? updates]) =>
      (SettlementPersonBuilder()..update(updates))._build();

  _$SettlementPerson._({required this.id, required this.name}) : super._();
  @override
  SettlementPerson rebuild(void Function(SettlementPersonBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SettlementPersonBuilder toBuilder() =>
      SettlementPersonBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SettlementPerson && id == other.id && name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SettlementPerson')
          ..add('id', id)
          ..add('name', name))
        .toString();
  }
}

class SettlementPersonBuilder
    implements Builder<SettlementPerson, SettlementPersonBuilder> {
  _$SettlementPerson? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  SettlementPersonBuilder() {
    SettlementPerson._defaults(this);
  }

  SettlementPersonBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SettlementPerson other) {
    _$v = other as _$SettlementPerson;
  }

  @override
  void update(void Function(SettlementPersonBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SettlementPerson build() => _build();

  _$SettlementPerson _build() {
    final _$result = _$v ??
        _$SettlementPerson._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'SettlementPerson', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'SettlementPerson', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
