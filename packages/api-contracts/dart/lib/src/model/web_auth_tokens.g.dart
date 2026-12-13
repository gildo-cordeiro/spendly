// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'web_auth_tokens.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const WebAuthTokensTokenTypeEnum _$webAuthTokensTokenTypeEnum_bearer =
    const WebAuthTokensTokenTypeEnum._('bearer');

WebAuthTokensTokenTypeEnum _$webAuthTokensTokenTypeEnumValueOf(String name) {
  switch (name) {
    case 'bearer':
      return _$webAuthTokensTokenTypeEnum_bearer;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<WebAuthTokensTokenTypeEnum> _$webAuthTokensTokenTypeEnumValues =
    BuiltSet<WebAuthTokensTokenTypeEnum>(const <WebAuthTokensTokenTypeEnum>[
  _$webAuthTokensTokenTypeEnum_bearer,
]);

Serializer<WebAuthTokensTokenTypeEnum> _$webAuthTokensTokenTypeEnumSerializer =
    _$WebAuthTokensTokenTypeEnumSerializer();

class _$WebAuthTokensTokenTypeEnumSerializer
    implements PrimitiveSerializer<WebAuthTokensTokenTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'bearer': 'Bearer',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Bearer': 'bearer',
  };

  @override
  final Iterable<Type> types = const <Type>[WebAuthTokensTokenTypeEnum];
  @override
  final String wireName = 'WebAuthTokensTokenTypeEnum';

  @override
  Object serialize(Serializers serializers, WebAuthTokensTokenTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  WebAuthTokensTokenTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      WebAuthTokensTokenTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$WebAuthTokens extends WebAuthTokens {
  @override
  final String accessToken;
  @override
  final DateTime accessTokenExpiresAt;
  @override
  final WebAuthTokensTokenTypeEnum tokenType;
  @override
  final User user;

  factory _$WebAuthTokens([void Function(WebAuthTokensBuilder)? updates]) =>
      (WebAuthTokensBuilder()..update(updates))._build();

  _$WebAuthTokens._(
      {required this.accessToken,
      required this.accessTokenExpiresAt,
      required this.tokenType,
      required this.user})
      : super._();
  @override
  WebAuthTokens rebuild(void Function(WebAuthTokensBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WebAuthTokensBuilder toBuilder() => WebAuthTokensBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WebAuthTokens &&
        accessToken == other.accessToken &&
        accessTokenExpiresAt == other.accessTokenExpiresAt &&
        tokenType == other.tokenType &&
        user == other.user;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accessToken.hashCode);
    _$hash = $jc(_$hash, accessTokenExpiresAt.hashCode);
    _$hash = $jc(_$hash, tokenType.hashCode);
    _$hash = $jc(_$hash, user.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WebAuthTokens')
          ..add('accessToken', accessToken)
          ..add('accessTokenExpiresAt', accessTokenExpiresAt)
          ..add('tokenType', tokenType)
          ..add('user', user))
        .toString();
  }
}

class WebAuthTokensBuilder
    implements Builder<WebAuthTokens, WebAuthTokensBuilder> {
  _$WebAuthTokens? _$v;

  String? _accessToken;
  String? get accessToken => _$this._accessToken;
  set accessToken(String? accessToken) => _$this._accessToken = accessToken;

  DateTime? _accessTokenExpiresAt;
  DateTime? get accessTokenExpiresAt => _$this._accessTokenExpiresAt;
  set accessTokenExpiresAt(DateTime? accessTokenExpiresAt) =>
      _$this._accessTokenExpiresAt = accessTokenExpiresAt;

  WebAuthTokensTokenTypeEnum? _tokenType;
  WebAuthTokensTokenTypeEnum? get tokenType => _$this._tokenType;
  set tokenType(WebAuthTokensTokenTypeEnum? tokenType) =>
      _$this._tokenType = tokenType;

  UserBuilder? _user;
  UserBuilder get user => _$this._user ??= UserBuilder();
  set user(UserBuilder? user) => _$this._user = user;

  WebAuthTokensBuilder() {
    WebAuthTokens._defaults(this);
  }

  WebAuthTokensBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accessToken = $v.accessToken;
      _accessTokenExpiresAt = $v.accessTokenExpiresAt;
      _tokenType = $v.tokenType;
      _user = $v.user.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WebAuthTokens other) {
    _$v = other as _$WebAuthTokens;
  }

  @override
  void update(void Function(WebAuthTokensBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WebAuthTokens build() => _build();

  _$WebAuthTokens _build() {
    _$WebAuthTokens _$result;
    try {
      _$result = _$v ??
          _$WebAuthTokens._(
            accessToken: BuiltValueNullFieldError.checkNotNull(
                accessToken, r'WebAuthTokens', 'accessToken'),
            accessTokenExpiresAt: BuiltValueNullFieldError.checkNotNull(
                accessTokenExpiresAt, r'WebAuthTokens', 'accessTokenExpiresAt'),
            tokenType: BuiltValueNullFieldError.checkNotNull(
                tokenType, r'WebAuthTokens', 'tokenType'),
            user: user.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'user';
        user.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'WebAuthTokens', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
