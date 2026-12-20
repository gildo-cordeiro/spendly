// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_account_member.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SharedAccountMemberRoleEnum _$sharedAccountMemberRoleEnum_ADMIN =
    const SharedAccountMemberRoleEnum._('ADMIN');
const SharedAccountMemberRoleEnum _$sharedAccountMemberRoleEnum_MEMBER =
    const SharedAccountMemberRoleEnum._('MEMBER');

SharedAccountMemberRoleEnum _$sharedAccountMemberRoleEnumValueOf(String name) {
  switch (name) {
    case 'ADMIN':
      return _$sharedAccountMemberRoleEnum_ADMIN;
    case 'MEMBER':
      return _$sharedAccountMemberRoleEnum_MEMBER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SharedAccountMemberRoleEnum>
    _$sharedAccountMemberRoleEnumValues =
    BuiltSet<SharedAccountMemberRoleEnum>(const <SharedAccountMemberRoleEnum>[
  _$sharedAccountMemberRoleEnum_ADMIN,
  _$sharedAccountMemberRoleEnum_MEMBER,
]);

Serializer<SharedAccountMemberRoleEnum>
    _$sharedAccountMemberRoleEnumSerializer =
    _$SharedAccountMemberRoleEnumSerializer();

class _$SharedAccountMemberRoleEnumSerializer
    implements PrimitiveSerializer<SharedAccountMemberRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ADMIN': 'ADMIN',
    'MEMBER': 'MEMBER',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ADMIN': 'ADMIN',
    'MEMBER': 'MEMBER',
  };

  @override
  final Iterable<Type> types = const <Type>[SharedAccountMemberRoleEnum];
  @override
  final String wireName = 'SharedAccountMemberRoleEnum';

  @override
  Object serialize(Serializers serializers, SharedAccountMemberRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SharedAccountMemberRoleEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SharedAccountMemberRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SharedAccountMember extends SharedAccountMember {
  @override
  final DateTime joinedAt;
  @override
  final String name;
  @override
  final SharedAccountMemberRoleEnum role;
  @override
  final String userId;

  factory _$SharedAccountMember(
          [void Function(SharedAccountMemberBuilder)? updates]) =>
      (SharedAccountMemberBuilder()..update(updates))._build();

  _$SharedAccountMember._(
      {required this.joinedAt,
      required this.name,
      required this.role,
      required this.userId})
      : super._();
  @override
  SharedAccountMember rebuild(
          void Function(SharedAccountMemberBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SharedAccountMemberBuilder toBuilder() =>
      SharedAccountMemberBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SharedAccountMember &&
        joinedAt == other.joinedAt &&
        name == other.name &&
        role == other.role &&
        userId == other.userId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, joinedAt.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SharedAccountMember')
          ..add('joinedAt', joinedAt)
          ..add('name', name)
          ..add('role', role)
          ..add('userId', userId))
        .toString();
  }
}

class SharedAccountMemberBuilder
    implements Builder<SharedAccountMember, SharedAccountMemberBuilder> {
  _$SharedAccountMember? _$v;

  DateTime? _joinedAt;
  DateTime? get joinedAt => _$this._joinedAt;
  set joinedAt(DateTime? joinedAt) => _$this._joinedAt = joinedAt;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  SharedAccountMemberRoleEnum? _role;
  SharedAccountMemberRoleEnum? get role => _$this._role;
  set role(SharedAccountMemberRoleEnum? role) => _$this._role = role;

  String? _userId;
  String? get userId => _$this._userId;
  set userId(String? userId) => _$this._userId = userId;

  SharedAccountMemberBuilder() {
    SharedAccountMember._defaults(this);
  }

  SharedAccountMemberBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _joinedAt = $v.joinedAt;
      _name = $v.name;
      _role = $v.role;
      _userId = $v.userId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SharedAccountMember other) {
    _$v = other as _$SharedAccountMember;
  }

  @override
  void update(void Function(SharedAccountMemberBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SharedAccountMember build() => _build();

  _$SharedAccountMember _build() {
    final _$result = _$v ??
        _$SharedAccountMember._(
          joinedAt: BuiltValueNullFieldError.checkNotNull(
              joinedAt, r'SharedAccountMember', 'joinedAt'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'SharedAccountMember', 'name'),
          role: BuiltValueNullFieldError.checkNotNull(
              role, r'SharedAccountMember', 'role'),
          userId: BuiltValueNullFieldError.checkNotNull(
              userId, r'SharedAccountMember', 'userId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
