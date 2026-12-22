// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connector_authorization_preview.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ConnectorAuthorizationPreview extends ConnectorAuthorizationPreview {
  @override
  final String clientName;
  @override
  final BuiltList<String> permissions;
  @override
  final String redirectHost;
  @override
  final String redirectUri;

  factory _$ConnectorAuthorizationPreview(
          [void Function(ConnectorAuthorizationPreviewBuilder)? updates]) =>
      (ConnectorAuthorizationPreviewBuilder()..update(updates))._build();

  _$ConnectorAuthorizationPreview._(
      {required this.clientName,
      required this.permissions,
      required this.redirectHost,
      required this.redirectUri})
      : super._();
  @override
  ConnectorAuthorizationPreview rebuild(
          void Function(ConnectorAuthorizationPreviewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ConnectorAuthorizationPreviewBuilder toBuilder() =>
      ConnectorAuthorizationPreviewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ConnectorAuthorizationPreview &&
        clientName == other.clientName &&
        permissions == other.permissions &&
        redirectHost == other.redirectHost &&
        redirectUri == other.redirectUri;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clientName.hashCode);
    _$hash = $jc(_$hash, permissions.hashCode);
    _$hash = $jc(_$hash, redirectHost.hashCode);
    _$hash = $jc(_$hash, redirectUri.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ConnectorAuthorizationPreview')
          ..add('clientName', clientName)
          ..add('permissions', permissions)
          ..add('redirectHost', redirectHost)
          ..add('redirectUri', redirectUri))
        .toString();
  }
}

class ConnectorAuthorizationPreviewBuilder
    implements
        Builder<ConnectorAuthorizationPreview,
            ConnectorAuthorizationPreviewBuilder> {
  _$ConnectorAuthorizationPreview? _$v;

  String? _clientName;
  String? get clientName => _$this._clientName;
  set clientName(String? clientName) => _$this._clientName = clientName;

  ListBuilder<String>? _permissions;
  ListBuilder<String> get permissions =>
      _$this._permissions ??= ListBuilder<String>();
  set permissions(ListBuilder<String>? permissions) =>
      _$this._permissions = permissions;

  String? _redirectHost;
  String? get redirectHost => _$this._redirectHost;
  set redirectHost(String? redirectHost) => _$this._redirectHost = redirectHost;

  String? _redirectUri;
  String? get redirectUri => _$this._redirectUri;
  set redirectUri(String? redirectUri) => _$this._redirectUri = redirectUri;

  ConnectorAuthorizationPreviewBuilder() {
    ConnectorAuthorizationPreview._defaults(this);
  }

  ConnectorAuthorizationPreviewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clientName = $v.clientName;
      _permissions = $v.permissions.toBuilder();
      _redirectHost = $v.redirectHost;
      _redirectUri = $v.redirectUri;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ConnectorAuthorizationPreview other) {
    _$v = other as _$ConnectorAuthorizationPreview;
  }

  @override
  void update(void Function(ConnectorAuthorizationPreviewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ConnectorAuthorizationPreview build() => _build();

  _$ConnectorAuthorizationPreview _build() {
    _$ConnectorAuthorizationPreview _$result;
    try {
      _$result = _$v ??
          _$ConnectorAuthorizationPreview._(
            clientName: BuiltValueNullFieldError.checkNotNull(
                clientName, r'ConnectorAuthorizationPreview', 'clientName'),
            permissions: permissions.build(),
            redirectHost: BuiltValueNullFieldError.checkNotNull(
                redirectHost, r'ConnectorAuthorizationPreview', 'redirectHost'),
            redirectUri: BuiltValueNullFieldError.checkNotNull(
                redirectUri, r'ConnectorAuthorizationPreview', 'redirectUri'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'permissions';
        permissions.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ConnectorAuthorizationPreview', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
