// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forecast_shares.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ForecastShares extends ForecastShares {
  @override
  final int balanceBasisPoints;
  @override
  final int spentBasisPoints;
  @override
  final int transfersBasisPoints;
  @override
  final int upcomingFixedBasisPoints;
  @override
  final int upcomingInstallmentsBasisPoints;

  factory _$ForecastShares([void Function(ForecastSharesBuilder)? updates]) =>
      (ForecastSharesBuilder()..update(updates))._build();

  _$ForecastShares._(
      {required this.balanceBasisPoints,
      required this.spentBasisPoints,
      required this.transfersBasisPoints,
      required this.upcomingFixedBasisPoints,
      required this.upcomingInstallmentsBasisPoints})
      : super._();
  @override
  ForecastShares rebuild(void Function(ForecastSharesBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ForecastSharesBuilder toBuilder() => ForecastSharesBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ForecastShares &&
        balanceBasisPoints == other.balanceBasisPoints &&
        spentBasisPoints == other.spentBasisPoints &&
        transfersBasisPoints == other.transfersBasisPoints &&
        upcomingFixedBasisPoints == other.upcomingFixedBasisPoints &&
        upcomingInstallmentsBasisPoints ==
            other.upcomingInstallmentsBasisPoints;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, balanceBasisPoints.hashCode);
    _$hash = $jc(_$hash, spentBasisPoints.hashCode);
    _$hash = $jc(_$hash, transfersBasisPoints.hashCode);
    _$hash = $jc(_$hash, upcomingFixedBasisPoints.hashCode);
    _$hash = $jc(_$hash, upcomingInstallmentsBasisPoints.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ForecastShares')
          ..add('balanceBasisPoints', balanceBasisPoints)
          ..add('spentBasisPoints', spentBasisPoints)
          ..add('transfersBasisPoints', transfersBasisPoints)
          ..add('upcomingFixedBasisPoints', upcomingFixedBasisPoints)
          ..add('upcomingInstallmentsBasisPoints',
              upcomingInstallmentsBasisPoints))
        .toString();
  }
}

class ForecastSharesBuilder
    implements Builder<ForecastShares, ForecastSharesBuilder> {
  _$ForecastShares? _$v;

  int? _balanceBasisPoints;
  int? get balanceBasisPoints => _$this._balanceBasisPoints;
  set balanceBasisPoints(int? balanceBasisPoints) =>
      _$this._balanceBasisPoints = balanceBasisPoints;

  int? _spentBasisPoints;
  int? get spentBasisPoints => _$this._spentBasisPoints;
  set spentBasisPoints(int? spentBasisPoints) =>
      _$this._spentBasisPoints = spentBasisPoints;

  int? _transfersBasisPoints;
  int? get transfersBasisPoints => _$this._transfersBasisPoints;
  set transfersBasisPoints(int? transfersBasisPoints) =>
      _$this._transfersBasisPoints = transfersBasisPoints;

  int? _upcomingFixedBasisPoints;
  int? get upcomingFixedBasisPoints => _$this._upcomingFixedBasisPoints;
  set upcomingFixedBasisPoints(int? upcomingFixedBasisPoints) =>
      _$this._upcomingFixedBasisPoints = upcomingFixedBasisPoints;

  int? _upcomingInstallmentsBasisPoints;
  int? get upcomingInstallmentsBasisPoints =>
      _$this._upcomingInstallmentsBasisPoints;
  set upcomingInstallmentsBasisPoints(int? upcomingInstallmentsBasisPoints) =>
      _$this._upcomingInstallmentsBasisPoints = upcomingInstallmentsBasisPoints;

  ForecastSharesBuilder() {
    ForecastShares._defaults(this);
  }

  ForecastSharesBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _balanceBasisPoints = $v.balanceBasisPoints;
      _spentBasisPoints = $v.spentBasisPoints;
      _transfersBasisPoints = $v.transfersBasisPoints;
      _upcomingFixedBasisPoints = $v.upcomingFixedBasisPoints;
      _upcomingInstallmentsBasisPoints = $v.upcomingInstallmentsBasisPoints;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ForecastShares other) {
    _$v = other as _$ForecastShares;
  }

  @override
  void update(void Function(ForecastSharesBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ForecastShares build() => _build();

  _$ForecastShares _build() {
    final _$result = _$v ??
        _$ForecastShares._(
          balanceBasisPoints: BuiltValueNullFieldError.checkNotNull(
              balanceBasisPoints, r'ForecastShares', 'balanceBasisPoints'),
          spentBasisPoints: BuiltValueNullFieldError.checkNotNull(
              spentBasisPoints, r'ForecastShares', 'spentBasisPoints'),
          transfersBasisPoints: BuiltValueNullFieldError.checkNotNull(
              transfersBasisPoints, r'ForecastShares', 'transfersBasisPoints'),
          upcomingFixedBasisPoints: BuiltValueNullFieldError.checkNotNull(
              upcomingFixedBasisPoints,
              r'ForecastShares',
              'upcomingFixedBasisPoints'),
          upcomingInstallmentsBasisPoints:
              BuiltValueNullFieldError.checkNotNull(
                  upcomingInstallmentsBasisPoints,
                  r'ForecastShares',
                  'upcomingInstallmentsBasisPoints'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
