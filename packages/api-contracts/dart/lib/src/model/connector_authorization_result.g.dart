// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connector_authorization_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ConnectorAuthorizationResult extends ConnectorAuthorizationResult {
  @override
  final String redirectUrl;

  factory _$ConnectorAuthorizationResult(
          [void Function(ConnectorAuthorizationResultBuilder)? updates]) =>
      (ConnectorAuthorizationResultBuilder()..update(updates))._build();

  _$ConnectorAuthorizationResult._({required this.redirectUrl}) : super._();
  @override
  ConnectorAuthorizationResult rebuild(
          void Function(ConnectorAuthorizationResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ConnectorAuthorizationResultBuilder toBuilder() =>
      ConnectorAuthorizationResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ConnectorAuthorizationResult &&
        redirectUrl == other.redirectUrl;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, redirectUrl.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ConnectorAuthorizationResult')
          ..add('redirectUrl', redirectUrl))
        .toString();
  }
}

class ConnectorAuthorizationResultBuilder
    implements
        Builder<ConnectorAuthorizationResult,
            ConnectorAuthorizationResultBuilder> {
  _$ConnectorAuthorizationResult? _$v;

  String? _redirectUrl;
  String? get redirectUrl => _$this._redirectUrl;
  set redirectUrl(String? redirectUrl) => _$this._redirectUrl = redirectUrl;

  ConnectorAuthorizationResultBuilder() {
    ConnectorAuthorizationResult._defaults(this);
  }

  ConnectorAuthorizationResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _redirectUrl = $v.redirectUrl;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ConnectorAuthorizationResult other) {
    _$v = other as _$ConnectorAuthorizationResult;
  }

  @override
  void update(void Function(ConnectorAuthorizationResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ConnectorAuthorizationResult build() => _build();

  _$ConnectorAuthorizationResult _build() {
    final _$result = _$v ??
        _$ConnectorAuthorizationResult._(
          redirectUrl: BuiltValueNullFieldError.checkNotNull(
              redirectUrl, r'ConnectorAuthorizationResult', 'redirectUrl'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
