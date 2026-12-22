// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connector_authorization_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ConnectorAuthorizationRequest extends ConnectorAuthorizationRequest {
  @override
  final String clientId;
  @override
  final String codeChallenge;
  @override
  final String codeChallengeMethod;
  @override
  final String redirectUri;
  @override
  final String responseType;
  @override
  final String? state;

  factory _$ConnectorAuthorizationRequest(
          [void Function(ConnectorAuthorizationRequestBuilder)? updates]) =>
      (ConnectorAuthorizationRequestBuilder()..update(updates))._build();

  _$ConnectorAuthorizationRequest._(
      {required this.clientId,
      required this.codeChallenge,
      required this.codeChallengeMethod,
      required this.redirectUri,
      required this.responseType,
      this.state})
      : super._();
  @override
  ConnectorAuthorizationRequest rebuild(
          void Function(ConnectorAuthorizationRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ConnectorAuthorizationRequestBuilder toBuilder() =>
      ConnectorAuthorizationRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ConnectorAuthorizationRequest &&
        clientId == other.clientId &&
        codeChallenge == other.codeChallenge &&
        codeChallengeMethod == other.codeChallengeMethod &&
        redirectUri == other.redirectUri &&
        responseType == other.responseType &&
        state == other.state;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clientId.hashCode);
    _$hash = $jc(_$hash, codeChallenge.hashCode);
    _$hash = $jc(_$hash, codeChallengeMethod.hashCode);
    _$hash = $jc(_$hash, redirectUri.hashCode);
    _$hash = $jc(_$hash, responseType.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ConnectorAuthorizationRequest')
          ..add('clientId', clientId)
          ..add('codeChallenge', codeChallenge)
          ..add('codeChallengeMethod', codeChallengeMethod)
          ..add('redirectUri', redirectUri)
          ..add('responseType', responseType)
          ..add('state', state))
        .toString();
  }
}

class ConnectorAuthorizationRequestBuilder
    implements
        Builder<ConnectorAuthorizationRequest,
            ConnectorAuthorizationRequestBuilder> {
  _$ConnectorAuthorizationRequest? _$v;

  String? _clientId;
  String? get clientId => _$this._clientId;
  set clientId(String? clientId) => _$this._clientId = clientId;

  String? _codeChallenge;
  String? get codeChallenge => _$this._codeChallenge;
  set codeChallenge(String? codeChallenge) =>
      _$this._codeChallenge = codeChallenge;

  String? _codeChallengeMethod;
  String? get codeChallengeMethod => _$this._codeChallengeMethod;
  set codeChallengeMethod(String? codeChallengeMethod) =>
      _$this._codeChallengeMethod = codeChallengeMethod;

  String? _redirectUri;
  String? get redirectUri => _$this._redirectUri;
  set redirectUri(String? redirectUri) => _$this._redirectUri = redirectUri;

  String? _responseType;
  String? get responseType => _$this._responseType;
  set responseType(String? responseType) => _$this._responseType = responseType;

  String? _state;
  String? get state => _$this._state;
  set state(String? state) => _$this._state = state;

  ConnectorAuthorizationRequestBuilder() {
    ConnectorAuthorizationRequest._defaults(this);
  }

  ConnectorAuthorizationRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clientId = $v.clientId;
      _codeChallenge = $v.codeChallenge;
      _codeChallengeMethod = $v.codeChallengeMethod;
      _redirectUri = $v.redirectUri;
      _responseType = $v.responseType;
      _state = $v.state;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ConnectorAuthorizationRequest other) {
    _$v = other as _$ConnectorAuthorizationRequest;
  }

  @override
  void update(void Function(ConnectorAuthorizationRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ConnectorAuthorizationRequest build() => _build();

  _$ConnectorAuthorizationRequest _build() {
    final _$result = _$v ??
        _$ConnectorAuthorizationRequest._(
          clientId: BuiltValueNullFieldError.checkNotNull(
              clientId, r'ConnectorAuthorizationRequest', 'clientId'),
          codeChallenge: BuiltValueNullFieldError.checkNotNull(
              codeChallenge, r'ConnectorAuthorizationRequest', 'codeChallenge'),
          codeChallengeMethod: BuiltValueNullFieldError.checkNotNull(
              codeChallengeMethod,
              r'ConnectorAuthorizationRequest',
              'codeChallengeMethod'),
          redirectUri: BuiltValueNullFieldError.checkNotNull(
              redirectUri, r'ConnectorAuthorizationRequest', 'redirectUri'),
          responseType: BuiltValueNullFieldError.checkNotNull(
              responseType, r'ConnectorAuthorizationRequest', 'responseType'),
          state: state,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
