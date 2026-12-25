// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_member.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SettlementMember extends SettlementMember {
  @override
  final int balanceCents;
  @override
  final int paidCents;
  @override
  final SettlementPerson person;
  @override
  final int settledCents;
  @override
  final int shareBasisPoints;
  @override
  final int shareCents;

  factory _$SettlementMember(
          [void Function(SettlementMemberBuilder)? updates]) =>
      (SettlementMemberBuilder()..update(updates))._build();

  _$SettlementMember._(
      {required this.balanceCents,
      required this.paidCents,
      required this.person,
      required this.settledCents,
      required this.shareBasisPoints,
      required this.shareCents})
      : super._();
  @override
  SettlementMember rebuild(void Function(SettlementMemberBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SettlementMemberBuilder toBuilder() =>
      SettlementMemberBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SettlementMember &&
        balanceCents == other.balanceCents &&
        paidCents == other.paidCents &&
        person == other.person &&
        settledCents == other.settledCents &&
        shareBasisPoints == other.shareBasisPoints &&
        shareCents == other.shareCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, balanceCents.hashCode);
    _$hash = $jc(_$hash, paidCents.hashCode);
    _$hash = $jc(_$hash, person.hashCode);
    _$hash = $jc(_$hash, settledCents.hashCode);
    _$hash = $jc(_$hash, shareBasisPoints.hashCode);
    _$hash = $jc(_$hash, shareCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SettlementMember')
          ..add('balanceCents', balanceCents)
          ..add('paidCents', paidCents)
          ..add('person', person)
          ..add('settledCents', settledCents)
          ..add('shareBasisPoints', shareBasisPoints)
          ..add('shareCents', shareCents))
        .toString();
  }
}

class SettlementMemberBuilder
    implements Builder<SettlementMember, SettlementMemberBuilder> {
  _$SettlementMember? _$v;

  int? _balanceCents;
  int? get balanceCents => _$this._balanceCents;
  set balanceCents(int? balanceCents) => _$this._balanceCents = balanceCents;

  int? _paidCents;
  int? get paidCents => _$this._paidCents;
  set paidCents(int? paidCents) => _$this._paidCents = paidCents;

  SettlementPersonBuilder? _person;
  SettlementPersonBuilder get person =>
      _$this._person ??= SettlementPersonBuilder();
  set person(SettlementPersonBuilder? person) => _$this._person = person;

  int? _settledCents;
  int? get settledCents => _$this._settledCents;
  set settledCents(int? settledCents) => _$this._settledCents = settledCents;

  int? _shareBasisPoints;
  int? get shareBasisPoints => _$this._shareBasisPoints;
  set shareBasisPoints(int? shareBasisPoints) =>
      _$this._shareBasisPoints = shareBasisPoints;

  int? _shareCents;
  int? get shareCents => _$this._shareCents;
  set shareCents(int? shareCents) => _$this._shareCents = shareCents;

  SettlementMemberBuilder() {
    SettlementMember._defaults(this);
  }

  SettlementMemberBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _balanceCents = $v.balanceCents;
      _paidCents = $v.paidCents;
      _person = $v.person.toBuilder();
      _settledCents = $v.settledCents;
      _shareBasisPoints = $v.shareBasisPoints;
      _shareCents = $v.shareCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SettlementMember other) {
    _$v = other as _$SettlementMember;
  }

  @override
  void update(void Function(SettlementMemberBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SettlementMember build() => _build();

  _$SettlementMember _build() {
    _$SettlementMember _$result;
    try {
      _$result = _$v ??
          _$SettlementMember._(
            balanceCents: BuiltValueNullFieldError.checkNotNull(
                balanceCents, r'SettlementMember', 'balanceCents'),
            paidCents: BuiltValueNullFieldError.checkNotNull(
                paidCents, r'SettlementMember', 'paidCents'),
            person: person.build(),
            settledCents: BuiltValueNullFieldError.checkNotNull(
                settledCents, r'SettlementMember', 'settledCents'),
            shareBasisPoints: BuiltValueNullFieldError.checkNotNull(
                shareBasisPoints, r'SettlementMember', 'shareBasisPoints'),
            shareCents: BuiltValueNullFieldError.checkNotNull(
                shareCents, r'SettlementMember', 'shareCents'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'person';
        person.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SettlementMember', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
