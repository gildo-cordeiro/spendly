// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'yield_estimate.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$YieldEstimate extends YieldEstimate {
  @override
  final int cdiAnnualBasisPoints;
  @override
  final int cdiPercent;
  @override
  final int grossCents;
  @override
  final int iofCents;
  @override
  final int irCents;
  @override
  final int netCents;
  @override
  final Date ratesUpTo;
  @override
  final Date sinceDate;

  factory _$YieldEstimate([void Function(YieldEstimateBuilder)? updates]) =>
      (YieldEstimateBuilder()..update(updates))._build();

  _$YieldEstimate._(
      {required this.cdiAnnualBasisPoints,
      required this.cdiPercent,
      required this.grossCents,
      required this.iofCents,
      required this.irCents,
      required this.netCents,
      required this.ratesUpTo,
      required this.sinceDate})
      : super._();
  @override
  YieldEstimate rebuild(void Function(YieldEstimateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  YieldEstimateBuilder toBuilder() => YieldEstimateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is YieldEstimate &&
        cdiAnnualBasisPoints == other.cdiAnnualBasisPoints &&
        cdiPercent == other.cdiPercent &&
        grossCents == other.grossCents &&
        iofCents == other.iofCents &&
        irCents == other.irCents &&
        netCents == other.netCents &&
        ratesUpTo == other.ratesUpTo &&
        sinceDate == other.sinceDate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, cdiAnnualBasisPoints.hashCode);
    _$hash = $jc(_$hash, cdiPercent.hashCode);
    _$hash = $jc(_$hash, grossCents.hashCode);
    _$hash = $jc(_$hash, iofCents.hashCode);
    _$hash = $jc(_$hash, irCents.hashCode);
    _$hash = $jc(_$hash, netCents.hashCode);
    _$hash = $jc(_$hash, ratesUpTo.hashCode);
    _$hash = $jc(_$hash, sinceDate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'YieldEstimate')
          ..add('cdiAnnualBasisPoints', cdiAnnualBasisPoints)
          ..add('cdiPercent', cdiPercent)
          ..add('grossCents', grossCents)
          ..add('iofCents', iofCents)
          ..add('irCents', irCents)
          ..add('netCents', netCents)
          ..add('ratesUpTo', ratesUpTo)
          ..add('sinceDate', sinceDate))
        .toString();
  }
}

class YieldEstimateBuilder
    implements Builder<YieldEstimate, YieldEstimateBuilder> {
  _$YieldEstimate? _$v;

  int? _cdiAnnualBasisPoints;
  int? get cdiAnnualBasisPoints => _$this._cdiAnnualBasisPoints;
  set cdiAnnualBasisPoints(int? cdiAnnualBasisPoints) =>
      _$this._cdiAnnualBasisPoints = cdiAnnualBasisPoints;

  int? _cdiPercent;
  int? get cdiPercent => _$this._cdiPercent;
  set cdiPercent(int? cdiPercent) => _$this._cdiPercent = cdiPercent;

  int? _grossCents;
  int? get grossCents => _$this._grossCents;
  set grossCents(int? grossCents) => _$this._grossCents = grossCents;

  int? _iofCents;
  int? get iofCents => _$this._iofCents;
  set iofCents(int? iofCents) => _$this._iofCents = iofCents;

  int? _irCents;
  int? get irCents => _$this._irCents;
  set irCents(int? irCents) => _$this._irCents = irCents;

  int? _netCents;
  int? get netCents => _$this._netCents;
  set netCents(int? netCents) => _$this._netCents = netCents;

  Date? _ratesUpTo;
  Date? get ratesUpTo => _$this._ratesUpTo;
  set ratesUpTo(Date? ratesUpTo) => _$this._ratesUpTo = ratesUpTo;

  Date? _sinceDate;
  Date? get sinceDate => _$this._sinceDate;
  set sinceDate(Date? sinceDate) => _$this._sinceDate = sinceDate;

  YieldEstimateBuilder() {
    YieldEstimate._defaults(this);
  }

  YieldEstimateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _cdiAnnualBasisPoints = $v.cdiAnnualBasisPoints;
      _cdiPercent = $v.cdiPercent;
      _grossCents = $v.grossCents;
      _iofCents = $v.iofCents;
      _irCents = $v.irCents;
      _netCents = $v.netCents;
      _ratesUpTo = $v.ratesUpTo;
      _sinceDate = $v.sinceDate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(YieldEstimate other) {
    _$v = other as _$YieldEstimate;
  }

  @override
  void update(void Function(YieldEstimateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  YieldEstimate build() => _build();

  _$YieldEstimate _build() {
    final _$result = _$v ??
        _$YieldEstimate._(
          cdiAnnualBasisPoints: BuiltValueNullFieldError.checkNotNull(
              cdiAnnualBasisPoints, r'YieldEstimate', 'cdiAnnualBasisPoints'),
          cdiPercent: BuiltValueNullFieldError.checkNotNull(
              cdiPercent, r'YieldEstimate', 'cdiPercent'),
          grossCents: BuiltValueNullFieldError.checkNotNull(
              grossCents, r'YieldEstimate', 'grossCents'),
          iofCents: BuiltValueNullFieldError.checkNotNull(
              iofCents, r'YieldEstimate', 'iofCents'),
          irCents: BuiltValueNullFieldError.checkNotNull(
              irCents, r'YieldEstimate', 'irCents'),
          netCents: BuiltValueNullFieldError.checkNotNull(
              netCents, r'YieldEstimate', 'netCents'),
          ratesUpTo: BuiltValueNullFieldError.checkNotNull(
              ratesUpTo, r'YieldEstimate', 'ratesUpTo'),
          sinceDate: BuiltValueNullFieldError.checkNotNull(
              sinceDate, r'YieldEstimate', 'sinceDate'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
