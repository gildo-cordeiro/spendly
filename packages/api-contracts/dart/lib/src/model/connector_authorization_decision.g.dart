// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connector_authorization_decision.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ConnectorAuthorizationDecision extends ConnectorAuthorizationDecision {
  @override
  final bool approve;
  @override
  final ConnectorAuthorizationRequest request;

  factory _$ConnectorAuthorizationDecision(
          [void Function(ConnectorAuthorizationDecisionBuilder)? updates]) =>
      (ConnectorAuthorizationDecisionBuilder()..update(updates))._build();

  _$ConnectorAuthorizationDecision._(
      {required this.approve, required this.request})
      : super._();
  @override
  ConnectorAuthorizationDecision rebuild(
          void Function(ConnectorAuthorizationDecisionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ConnectorAuthorizationDecisionBuilder toBuilder() =>
      ConnectorAuthorizationDecisionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ConnectorAuthorizationDecision &&
        approve == other.approve &&
        request == other.request;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, approve.hashCode);
    _$hash = $jc(_$hash, request.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ConnectorAuthorizationDecision')
          ..add('approve', approve)
          ..add('request', request))
        .toString();
  }
}

class ConnectorAuthorizationDecisionBuilder
    implements
        Builder<ConnectorAuthorizationDecision,
            ConnectorAuthorizationDecisionBuilder> {
  _$ConnectorAuthorizationDecision? _$v;

  bool? _approve;
  bool? get approve => _$this._approve;
  set approve(bool? approve) => _$this._approve = approve;

  ConnectorAuthorizationRequestBuilder? _request;
  ConnectorAuthorizationRequestBuilder get request =>
      _$this._request ??= ConnectorAuthorizationRequestBuilder();
  set request(ConnectorAuthorizationRequestBuilder? request) =>
      _$this._request = request;

  ConnectorAuthorizationDecisionBuilder() {
    ConnectorAuthorizationDecision._defaults(this);
  }

  ConnectorAuthorizationDecisionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _approve = $v.approve;
      _request = $v.request.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ConnectorAuthorizationDecision other) {
    _$v = other as _$ConnectorAuthorizationDecision;
  }

  @override
  void update(void Function(ConnectorAuthorizationDecisionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ConnectorAuthorizationDecision build() => _build();

  _$ConnectorAuthorizationDecision _build() {
    _$ConnectorAuthorizationDecision _$result;
    try {
      _$result = _$v ??
          _$ConnectorAuthorizationDecision._(
            approve: BuiltValueNullFieldError.checkNotNull(
                approve, r'ConnectorAuthorizationDecision', 'approve'),
            request: request.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'request';
        request.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ConnectorAuthorizationDecision', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
