// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$InvitationRequest extends InvitationRequest {
  @override
  final String email;

  factory _$InvitationRequest(
          [void Function(InvitationRequestBuilder)? updates]) =>
      (InvitationRequestBuilder()..update(updates))._build();

  _$InvitationRequest._({required this.email}) : super._();
  @override
  InvitationRequest rebuild(void Function(InvitationRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InvitationRequestBuilder toBuilder() =>
      InvitationRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InvitationRequest && email == other.email;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InvitationRequest')
          ..add('email', email))
        .toString();
  }
}

class InvitationRequestBuilder
    implements Builder<InvitationRequest, InvitationRequestBuilder> {
  _$InvitationRequest? _$v;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  InvitationRequestBuilder() {
    InvitationRequest._defaults(this);
  }

  InvitationRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _email = $v.email;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InvitationRequest other) {
    _$v = other as _$InvitationRequest;
  }

  @override
  void update(void Function(InvitationRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InvitationRequest build() => _build();

  _$InvitationRequest _build() {
    final _$result = _$v ??
        _$InvitationRequest._(
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'InvitationRequest', 'email'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
