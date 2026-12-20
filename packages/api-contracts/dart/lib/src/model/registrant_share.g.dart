// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'registrant_share.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RegistrantShare extends RegistrantShare {
  @override
  final String name;
  @override
  final int shareBasisPoints;
  @override
  final int totalCents;
  @override
  final String userId;

  factory _$RegistrantShare([void Function(RegistrantShareBuilder)? updates]) =>
      (RegistrantShareBuilder()..update(updates))._build();

  _$RegistrantShare._(
      {required this.name,
      required this.shareBasisPoints,
      required this.totalCents,
      required this.userId})
      : super._();
  @override
  RegistrantShare rebuild(void Function(RegistrantShareBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RegistrantShareBuilder toBuilder() => RegistrantShareBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RegistrantShare &&
        name == other.name &&
        shareBasisPoints == other.shareBasisPoints &&
        totalCents == other.totalCents &&
        userId == other.userId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, shareBasisPoints.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RegistrantShare')
          ..add('name', name)
          ..add('shareBasisPoints', shareBasisPoints)
          ..add('totalCents', totalCents)
          ..add('userId', userId))
        .toString();
  }
}

class RegistrantShareBuilder
    implements Builder<RegistrantShare, RegistrantShareBuilder> {
  _$RegistrantShare? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _shareBasisPoints;
  int? get shareBasisPoints => _$this._shareBasisPoints;
  set shareBasisPoints(int? shareBasisPoints) =>
      _$this._shareBasisPoints = shareBasisPoints;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  String? _userId;
  String? get userId => _$this._userId;
  set userId(String? userId) => _$this._userId = userId;

  RegistrantShareBuilder() {
    RegistrantShare._defaults(this);
  }

  RegistrantShareBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _shareBasisPoints = $v.shareBasisPoints;
      _totalCents = $v.totalCents;
      _userId = $v.userId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RegistrantShare other) {
    _$v = other as _$RegistrantShare;
  }

  @override
  void update(void Function(RegistrantShareBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RegistrantShare build() => _build();

  _$RegistrantShare _build() {
    final _$result = _$v ??
        _$RegistrantShare._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'RegistrantShare', 'name'),
          shareBasisPoints: BuiltValueNullFieldError.checkNotNull(
              shareBasisPoints, r'RegistrantShare', 'shareBasisPoints'),
          totalCents: BuiltValueNullFieldError.checkNotNull(
              totalCents, r'RegistrantShare', 'totalCents'),
          userId: BuiltValueNullFieldError.checkNotNull(
              userId, r'RegistrantShare', 'userId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
