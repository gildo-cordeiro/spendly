// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'confirm_email_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ConfirmEmailRequest extends ConfirmEmailRequest {
  @override
  final String token;

  factory _$ConfirmEmailRequest(
          [void Function(ConfirmEmailRequestBuilder)? updates]) =>
      (ConfirmEmailRequestBuilder()..update(updates))._build();

  _$ConfirmEmailRequest._({required this.token}) : super._();
  @override
  ConfirmEmailRequest rebuild(
          void Function(ConfirmEmailRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ConfirmEmailRequestBuilder toBuilder() =>
      ConfirmEmailRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ConfirmEmailRequest && token == other.token;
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
    return (newBuiltValueToStringHelper(r'ConfirmEmailRequest')
          ..add('token', token))
        .toString();
  }
}

class ConfirmEmailRequestBuilder
    implements Builder<ConfirmEmailRequest, ConfirmEmailRequestBuilder> {
  _$ConfirmEmailRequest? _$v;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  ConfirmEmailRequestBuilder() {
    ConfirmEmailRequest._defaults(this);
  }

  ConfirmEmailRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _token = $v.token;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ConfirmEmailRequest other) {
    _$v = other as _$ConfirmEmailRequest;
  }

  @override
  void update(void Function(ConfirmEmailRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ConfirmEmailRequest build() => _build();

  _$ConfirmEmailRequest _build() {
    final _$result = _$v ??
        _$ConfirmEmailRequest._(
          token: BuiltValueNullFieldError.checkNotNull(
              token, r'ConfirmEmailRequest', 'token'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
