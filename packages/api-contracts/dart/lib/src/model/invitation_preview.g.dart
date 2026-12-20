// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_preview.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$InvitationPreview extends InvitationPreview {
  @override
  final String accountName;
  @override
  final DateTime expiresAt;
  @override
  final String invitedByName;

  factory _$InvitationPreview(
          [void Function(InvitationPreviewBuilder)? updates]) =>
      (InvitationPreviewBuilder()..update(updates))._build();

  _$InvitationPreview._(
      {required this.accountName,
      required this.expiresAt,
      required this.invitedByName})
      : super._();
  @override
  InvitationPreview rebuild(void Function(InvitationPreviewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InvitationPreviewBuilder toBuilder() =>
      InvitationPreviewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InvitationPreview &&
        accountName == other.accountName &&
        expiresAt == other.expiresAt &&
        invitedByName == other.invitedByName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountName.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jc(_$hash, invitedByName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InvitationPreview')
          ..add('accountName', accountName)
          ..add('expiresAt', expiresAt)
          ..add('invitedByName', invitedByName))
        .toString();
  }
}

class InvitationPreviewBuilder
    implements Builder<InvitationPreview, InvitationPreviewBuilder> {
  _$InvitationPreview? _$v;

  String? _accountName;
  String? get accountName => _$this._accountName;
  set accountName(String? accountName) => _$this._accountName = accountName;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  String? _invitedByName;
  String? get invitedByName => _$this._invitedByName;
  set invitedByName(String? invitedByName) =>
      _$this._invitedByName = invitedByName;

  InvitationPreviewBuilder() {
    InvitationPreview._defaults(this);
  }

  InvitationPreviewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountName = $v.accountName;
      _expiresAt = $v.expiresAt;
      _invitedByName = $v.invitedByName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InvitationPreview other) {
    _$v = other as _$InvitationPreview;
  }

  @override
  void update(void Function(InvitationPreviewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InvitationPreview build() => _build();

  _$InvitationPreview _build() {
    final _$result = _$v ??
        _$InvitationPreview._(
          accountName: BuiltValueNullFieldError.checkNotNull(
              accountName, r'InvitationPreview', 'accountName'),
          expiresAt: BuiltValueNullFieldError.checkNotNull(
              expiresAt, r'InvitationPreview', 'expiresAt'),
          invitedByName: BuiltValueNullFieldError.checkNotNull(
              invitedByName, r'InvitationPreview', 'invitedByName'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
