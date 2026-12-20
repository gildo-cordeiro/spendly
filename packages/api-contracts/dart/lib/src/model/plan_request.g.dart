// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlanRequest extends PlanRequest {
  @override
  final int incomeCents;
  @override
  final int? needsBasisPoints;
  @override
  final int? savingsBasisPoints;
  @override
  final int? wantsBasisPoints;

  factory _$PlanRequest([void Function(PlanRequestBuilder)? updates]) =>
      (PlanRequestBuilder()..update(updates))._build();

  _$PlanRequest._(
      {required this.incomeCents,
      this.needsBasisPoints,
      this.savingsBasisPoints,
      this.wantsBasisPoints})
      : super._();
  @override
  PlanRequest rebuild(void Function(PlanRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlanRequestBuilder toBuilder() => PlanRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlanRequest &&
        incomeCents == other.incomeCents &&
        needsBasisPoints == other.needsBasisPoints &&
        savingsBasisPoints == other.savingsBasisPoints &&
        wantsBasisPoints == other.wantsBasisPoints;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, incomeCents.hashCode);
    _$hash = $jc(_$hash, needsBasisPoints.hashCode);
    _$hash = $jc(_$hash, savingsBasisPoints.hashCode);
    _$hash = $jc(_$hash, wantsBasisPoints.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlanRequest')
          ..add('incomeCents', incomeCents)
          ..add('needsBasisPoints', needsBasisPoints)
          ..add('savingsBasisPoints', savingsBasisPoints)
          ..add('wantsBasisPoints', wantsBasisPoints))
        .toString();
  }
}

class PlanRequestBuilder implements Builder<PlanRequest, PlanRequestBuilder> {
  _$PlanRequest? _$v;

  int? _incomeCents;
  int? get incomeCents => _$this._incomeCents;
  set incomeCents(int? incomeCents) => _$this._incomeCents = incomeCents;

  int? _needsBasisPoints;
  int? get needsBasisPoints => _$this._needsBasisPoints;
  set needsBasisPoints(int? needsBasisPoints) =>
      _$this._needsBasisPoints = needsBasisPoints;

  int? _savingsBasisPoints;
  int? get savingsBasisPoints => _$this._savingsBasisPoints;
  set savingsBasisPoints(int? savingsBasisPoints) =>
      _$this._savingsBasisPoints = savingsBasisPoints;

  int? _wantsBasisPoints;
  int? get wantsBasisPoints => _$this._wantsBasisPoints;
  set wantsBasisPoints(int? wantsBasisPoints) =>
      _$this._wantsBasisPoints = wantsBasisPoints;

  PlanRequestBuilder() {
    PlanRequest._defaults(this);
  }

  PlanRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _incomeCents = $v.incomeCents;
      _needsBasisPoints = $v.needsBasisPoints;
      _savingsBasisPoints = $v.savingsBasisPoints;
      _wantsBasisPoints = $v.wantsBasisPoints;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlanRequest other) {
    _$v = other as _$PlanRequest;
  }

  @override
  void update(void Function(PlanRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlanRequest build() => _build();

  _$PlanRequest _build() {
    final _$result = _$v ??
        _$PlanRequest._(
          incomeCents: BuiltValueNullFieldError.checkNotNull(
              incomeCents, r'PlanRequest', 'incomeCents'),
          needsBasisPoints: needsBasisPoints,
          savingsBasisPoints: savingsBasisPoints,
          wantsBasisPoints: wantsBasisPoints,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
