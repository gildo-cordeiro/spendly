// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_account_member.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SharedAccountMember extends SharedAccountMember {
  @override
  final DateTime joinedAt;
  @override
  final String name;
  @override
  final String userId;

  factory _$SharedAccountMember(
          [void Function(SharedAccountMemberBuilder)? updates]) =>
      (SharedAccountMemberBuilder()..update(updates))._build();

  _$SharedAccountMember._(
      {required this.joinedAt, required this.name, required this.userId})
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
        userId == other.userId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, joinedAt.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SharedAccountMember')
          ..add('joinedAt', joinedAt)
          ..add('name', name)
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
          userId: BuiltValueNullFieldError.checkNotNull(
              userId, r'SharedAccountMember', 'userId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
