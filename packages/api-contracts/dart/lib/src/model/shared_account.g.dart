// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_account.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SharedAccount extends SharedAccount {
  @override
  final DateTime createdAt;
  @override
  final String id;
  @override
  final BuiltList<SharedAccountMember> members;
  @override
  final String name;

  factory _$SharedAccount([void Function(SharedAccountBuilder)? updates]) =>
      (SharedAccountBuilder()..update(updates))._build();

  _$SharedAccount._(
      {required this.createdAt,
      required this.id,
      required this.members,
      required this.name})
      : super._();
  @override
  SharedAccount rebuild(void Function(SharedAccountBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SharedAccountBuilder toBuilder() => SharedAccountBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SharedAccount &&
        createdAt == other.createdAt &&
        id == other.id &&
        members == other.members &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, members.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SharedAccount')
          ..add('createdAt', createdAt)
          ..add('id', id)
          ..add('members', members)
          ..add('name', name))
        .toString();
  }
}

class SharedAccountBuilder
    implements Builder<SharedAccount, SharedAccountBuilder> {
  _$SharedAccount? _$v;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ListBuilder<SharedAccountMember>? _members;
  ListBuilder<SharedAccountMember> get members =>
      _$this._members ??= ListBuilder<SharedAccountMember>();
  set members(ListBuilder<SharedAccountMember>? members) =>
      _$this._members = members;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  SharedAccountBuilder() {
    SharedAccount._defaults(this);
  }

  SharedAccountBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _createdAt = $v.createdAt;
      _id = $v.id;
      _members = $v.members.toBuilder();
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SharedAccount other) {
    _$v = other as _$SharedAccount;
  }

  @override
  void update(void Function(SharedAccountBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SharedAccount build() => _build();

  _$SharedAccount _build() {
    _$SharedAccount _$result;
    try {
      _$result = _$v ??
          _$SharedAccount._(
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'SharedAccount', 'createdAt'),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'SharedAccount', 'id'),
            members: members.build(),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'SharedAccount', 'name'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'members';
        members.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SharedAccount', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
