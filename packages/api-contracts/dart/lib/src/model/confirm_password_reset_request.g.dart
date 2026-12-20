// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'confirm_password_reset_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ConfirmPasswordResetRequest extends ConfirmPasswordResetRequest {
  @override
  final String newPassword;
  @override
  final String token;

  factory _$ConfirmPasswordResetRequest(
          [void Function(ConfirmPasswordResetRequestBuilder)? updates]) =>
      (ConfirmPasswordResetRequestBuilder()..update(updates))._build();

  _$ConfirmPasswordResetRequest._(
      {required this.newPassword, required this.token})
      : super._();
  @override
  ConfirmPasswordResetRequest rebuild(
          void Function(ConfirmPasswordResetRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ConfirmPasswordResetRequestBuilder toBuilder() =>
      ConfirmPasswordResetRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ConfirmPasswordResetRequest &&
        newPassword == other.newPassword &&
        token == other.token;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, newPassword.hashCode);
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ConfirmPasswordResetRequest')
          ..add('newPassword', newPassword)
          ..add('token', token))
        .toString();
  }
}

class ConfirmPasswordResetRequestBuilder
    implements
        Builder<ConfirmPasswordResetRequest,
            ConfirmPasswordResetRequestBuilder> {
  _$ConfirmPasswordResetRequest? _$v;

  String? _newPassword;
  String? get newPassword => _$this._newPassword;
  set newPassword(String? newPassword) => _$this._newPassword = newPassword;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  ConfirmPasswordResetRequestBuilder() {
    ConfirmPasswordResetRequest._defaults(this);
  }

  ConfirmPasswordResetRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _newPassword = $v.newPassword;
      _token = $v.token;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ConfirmPasswordResetRequest other) {
    _$v = other as _$ConfirmPasswordResetRequest;
  }

  @override
  void update(void Function(ConfirmPasswordResetRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ConfirmPasswordResetRequest build() => _build();

  _$ConfirmPasswordResetRequest _build() {
    final _$result = _$v ??
        _$ConfirmPasswordResetRequest._(
          newPassword: BuiltValueNullFieldError.checkNotNull(
              newPassword, r'ConfirmPasswordResetRequest', 'newPassword'),
          token: BuiltValueNullFieldError.checkNotNull(
              token, r'ConfirmPasswordResetRequest', 'token'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
