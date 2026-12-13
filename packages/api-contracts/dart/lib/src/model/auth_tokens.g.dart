// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_tokens.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AuthTokensTokenTypeEnum _$authTokensTokenTypeEnum_bearer =
    const AuthTokensTokenTypeEnum._('bearer');

AuthTokensTokenTypeEnum _$authTokensTokenTypeEnumValueOf(String name) {
  switch (name) {
    case 'bearer':
      return _$authTokensTokenTypeEnum_bearer;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AuthTokensTokenTypeEnum> _$authTokensTokenTypeEnumValues =
    BuiltSet<AuthTokensTokenTypeEnum>(const <AuthTokensTokenTypeEnum>[
  _$authTokensTokenTypeEnum_bearer,
]);

Serializer<AuthTokensTokenTypeEnum> _$authTokensTokenTypeEnumSerializer =
    _$AuthTokensTokenTypeEnumSerializer();

class _$AuthTokensTokenTypeEnumSerializer
    implements PrimitiveSerializer<AuthTokensTokenTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'bearer': 'Bearer',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Bearer': 'bearer',
  };

  @override
  final Iterable<Type> types = const <Type>[AuthTokensTokenTypeEnum];
  @override
  final String wireName = 'AuthTokensTokenTypeEnum';

  @override
  Object serialize(Serializers serializers, AuthTokensTokenTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AuthTokensTokenTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AuthTokensTokenTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AuthTokens extends AuthTokens {
  @override
  final String accessToken;
  @override
  final DateTime accessTokenExpiresAt;
  @override
  final String refreshToken;
  @override
  final DateTime refreshTokenExpiresAt;
  @override
  final AuthTokensTokenTypeEnum tokenType;
  @override
  final User user;

  factory _$AuthTokens([void Function(AuthTokensBuilder)? updates]) =>
      (AuthTokensBuilder()..update(updates))._build();

  _$AuthTokens._(
      {required this.accessToken,
      required this.accessTokenExpiresAt,
      required this.refreshToken,
      required this.refreshTokenExpiresAt,
      required this.tokenType,
      required this.user})
      : super._();
  @override
  AuthTokens rebuild(void Function(AuthTokensBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AuthTokensBuilder toBuilder() => AuthTokensBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AuthTokens &&
        accessToken == other.accessToken &&
        accessTokenExpiresAt == other.accessTokenExpiresAt &&
        refreshToken == other.refreshToken &&
        refreshTokenExpiresAt == other.refreshTokenExpiresAt &&
        tokenType == other.tokenType &&
        user == other.user;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accessToken.hashCode);
    _$hash = $jc(_$hash, accessTokenExpiresAt.hashCode);
    _$hash = $jc(_$hash, refreshToken.hashCode);
    _$hash = $jc(_$hash, refreshTokenExpiresAt.hashCode);
    _$hash = $jc(_$hash, tokenType.hashCode);
    _$hash = $jc(_$hash, user.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AuthTokens')
          ..add('accessToken', accessToken)
          ..add('accessTokenExpiresAt', accessTokenExpiresAt)
          ..add('refreshToken', refreshToken)
          ..add('refreshTokenExpiresAt', refreshTokenExpiresAt)
          ..add('tokenType', tokenType)
          ..add('user', user))
        .toString();
  }
}

class AuthTokensBuilder implements Builder<AuthTokens, AuthTokensBuilder> {
  _$AuthTokens? _$v;

  String? _accessToken;
  String? get accessToken => _$this._accessToken;
  set accessToken(String? accessToken) => _$this._accessToken = accessToken;

  DateTime? _accessTokenExpiresAt;
  DateTime? get accessTokenExpiresAt => _$this._accessTokenExpiresAt;
  set accessTokenExpiresAt(DateTime? accessTokenExpiresAt) =>
      _$this._accessTokenExpiresAt = accessTokenExpiresAt;

  String? _refreshToken;
  String? get refreshToken => _$this._refreshToken;
  set refreshToken(String? refreshToken) => _$this._refreshToken = refreshToken;

  DateTime? _refreshTokenExpiresAt;
  DateTime? get refreshTokenExpiresAt => _$this._refreshTokenExpiresAt;
  set refreshTokenExpiresAt(DateTime? refreshTokenExpiresAt) =>
      _$this._refreshTokenExpiresAt = refreshTokenExpiresAt;

  AuthTokensTokenTypeEnum? _tokenType;
  AuthTokensTokenTypeEnum? get tokenType => _$this._tokenType;
  set tokenType(AuthTokensTokenTypeEnum? tokenType) =>
      _$this._tokenType = tokenType;

  UserBuilder? _user;
  UserBuilder get user => _$this._user ??= UserBuilder();
  set user(UserBuilder? user) => _$this._user = user;

  AuthTokensBuilder() {
    AuthTokens._defaults(this);
  }

  AuthTokensBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accessToken = $v.accessToken;
      _accessTokenExpiresAt = $v.accessTokenExpiresAt;
      _refreshToken = $v.refreshToken;
      _refreshTokenExpiresAt = $v.refreshTokenExpiresAt;
      _tokenType = $v.tokenType;
      _user = $v.user.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AuthTokens other) {
    _$v = other as _$AuthTokens;
  }

  @override
  void update(void Function(AuthTokensBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AuthTokens build() => _build();

  _$AuthTokens _build() {
    _$AuthTokens _$result;
    try {
      _$result = _$v ??
          _$AuthTokens._(
            accessToken: BuiltValueNullFieldError.checkNotNull(
                accessToken, r'AuthTokens', 'accessToken'),
            accessTokenExpiresAt: BuiltValueNullFieldError.checkNotNull(
                accessTokenExpiresAt, r'AuthTokens', 'accessTokenExpiresAt'),
            refreshToken: BuiltValueNullFieldError.checkNotNull(
                refreshToken, r'AuthTokens', 'refreshToken'),
            refreshTokenExpiresAt: BuiltValueNullFieldError.checkNotNull(
                refreshTokenExpiresAt, r'AuthTokens', 'refreshTokenExpiresAt'),
            tokenType: BuiltValueNullFieldError.checkNotNull(
                tokenType, r'AuthTokens', 'tokenType'),
            user: user.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'user';
        user.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AuthTokens', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
