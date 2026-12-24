// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_token_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DeviceTokenRequest extends DeviceTokenRequest {
  @override
  final String token;

  factory _$DeviceTokenRequest(
          [void Function(DeviceTokenRequestBuilder)? updates]) =>
      (DeviceTokenRequestBuilder()..update(updates))._build();

  _$DeviceTokenRequest._({required this.token}) : super._();
  @override
  DeviceTokenRequest rebuild(
          void Function(DeviceTokenRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DeviceTokenRequestBuilder toBuilder() =>
      DeviceTokenRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DeviceTokenRequest && token == other.token;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DeviceTokenRequest')
          ..add('token', token))
        .toString();
  }
}

class DeviceTokenRequestBuilder
    implements Builder<DeviceTokenRequest, DeviceTokenRequestBuilder> {
  _$DeviceTokenRequest? _$v;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  DeviceTokenRequestBuilder() {
    DeviceTokenRequest._defaults(this);
  }

  DeviceTokenRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _token = $v.token;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DeviceTokenRequest other) {
    _$v = other as _$DeviceTokenRequest;
  }

  @override
  void update(void Function(DeviceTokenRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DeviceTokenRequest build() => _build();

  _$DeviceTokenRequest _build() {
    final _$result = _$v ??
        _$DeviceTokenRequest._(
          token: BuiltValueNullFieldError.checkNotNull(
              token, r'DeviceTokenRequest', 'token'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
