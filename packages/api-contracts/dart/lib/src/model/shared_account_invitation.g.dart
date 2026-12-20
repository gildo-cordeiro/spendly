// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_account_invitation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SharedAccountInvitationStatusEnum
    _$sharedAccountInvitationStatusEnum_PENDING =
    const SharedAccountInvitationStatusEnum._('PENDING');
const SharedAccountInvitationStatusEnum
    _$sharedAccountInvitationStatusEnum_ACCEPTED =
    const SharedAccountInvitationStatusEnum._('ACCEPTED');
const SharedAccountInvitationStatusEnum
    _$sharedAccountInvitationStatusEnum_DECLINED =
    const SharedAccountInvitationStatusEnum._('DECLINED');
const SharedAccountInvitationStatusEnum
    _$sharedAccountInvitationStatusEnum_CANCELED =
    const SharedAccountInvitationStatusEnum._('CANCELED');

SharedAccountInvitationStatusEnum _$sharedAccountInvitationStatusEnumValueOf(
    String name) {
  switch (name) {
    case 'PENDING':
      return _$sharedAccountInvitationStatusEnum_PENDING;
    case 'ACCEPTED':
      return _$sharedAccountInvitationStatusEnum_ACCEPTED;
    case 'DECLINED':
      return _$sharedAccountInvitationStatusEnum_DECLINED;
    case 'CANCELED':
      return _$sharedAccountInvitationStatusEnum_CANCELED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SharedAccountInvitationStatusEnum>
    _$sharedAccountInvitationStatusEnumValues = BuiltSet<
        SharedAccountInvitationStatusEnum>(const <SharedAccountInvitationStatusEnum>[
  _$sharedAccountInvitationStatusEnum_PENDING,
  _$sharedAccountInvitationStatusEnum_ACCEPTED,
  _$sharedAccountInvitationStatusEnum_DECLINED,
  _$sharedAccountInvitationStatusEnum_CANCELED,
]);

Serializer<SharedAccountInvitationStatusEnum>
    _$sharedAccountInvitationStatusEnumSerializer =
    _$SharedAccountInvitationStatusEnumSerializer();

class _$SharedAccountInvitationStatusEnumSerializer
    implements PrimitiveSerializer<SharedAccountInvitationStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PENDING': 'PENDING',
    'ACCEPTED': 'ACCEPTED',
    'DECLINED': 'DECLINED',
    'CANCELED': 'CANCELED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PENDING': 'PENDING',
    'ACCEPTED': 'ACCEPTED',
    'DECLINED': 'DECLINED',
    'CANCELED': 'CANCELED',
  };

  @override
  final Iterable<Type> types = const <Type>[SharedAccountInvitationStatusEnum];
  @override
  final String wireName = 'SharedAccountInvitationStatusEnum';

  @override
  Object serialize(
          Serializers serializers, SharedAccountInvitationStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SharedAccountInvitationStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SharedAccountInvitationStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SharedAccountInvitation extends SharedAccountInvitation {
  @override
  final DateTime createdAt;
  @override
  final String email;
  @override
  final DateTime expiresAt;
  @override
  final String id;
  @override
  final SharedAccountInvitationStatusEnum status;

  factory _$SharedAccountInvitation(
          [void Function(SharedAccountInvitationBuilder)? updates]) =>
      (SharedAccountInvitationBuilder()..update(updates))._build();

  _$SharedAccountInvitation._(
      {required this.createdAt,
      required this.email,
      required this.expiresAt,
      required this.id,
      required this.status})
      : super._();
  @override
  SharedAccountInvitation rebuild(
          void Function(SharedAccountInvitationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SharedAccountInvitationBuilder toBuilder() =>
      SharedAccountInvitationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SharedAccountInvitation &&
        createdAt == other.createdAt &&
        email == other.email &&
        expiresAt == other.expiresAt &&
        id == other.id &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SharedAccountInvitation')
          ..add('createdAt', createdAt)
          ..add('email', email)
          ..add('expiresAt', expiresAt)
          ..add('id', id)
          ..add('status', status))
        .toString();
  }
}

class SharedAccountInvitationBuilder
    implements
        Builder<SharedAccountInvitation, SharedAccountInvitationBuilder> {
  _$SharedAccountInvitation? _$v;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  SharedAccountInvitationStatusEnum? _status;
  SharedAccountInvitationStatusEnum? get status => _$this._status;
  set status(SharedAccountInvitationStatusEnum? status) =>
      _$this._status = status;

  SharedAccountInvitationBuilder() {
    SharedAccountInvitation._defaults(this);
  }

  SharedAccountInvitationBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _createdAt = $v.createdAt;
      _email = $v.email;
      _expiresAt = $v.expiresAt;
      _id = $v.id;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SharedAccountInvitation other) {
    _$v = other as _$SharedAccountInvitation;
  }

  @override
  void update(void Function(SharedAccountInvitationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SharedAccountInvitation build() => _build();

  _$SharedAccountInvitation _build() {
    final _$result = _$v ??
        _$SharedAccountInvitation._(
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'SharedAccountInvitation', 'createdAt'),
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'SharedAccountInvitation', 'email'),
          expiresAt: BuiltValueNullFieldError.checkNotNull(
              expiresAt, r'SharedAccountInvitation', 'expiresAt'),
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'SharedAccountInvitation', 'id'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'SharedAccountInvitation', 'status'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
