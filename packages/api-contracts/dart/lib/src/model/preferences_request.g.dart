// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preferences_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PreferencesRequest extends PreferencesRequest {
  @override
  final bool incomeTrackingEnabled;

  factory _$PreferencesRequest(
          [void Function(PreferencesRequestBuilder)? updates]) =>
      (PreferencesRequestBuilder()..update(updates))._build();

  _$PreferencesRequest._({required this.incomeTrackingEnabled}) : super._();
  @override
  PreferencesRequest rebuild(
          void Function(PreferencesRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PreferencesRequestBuilder toBuilder() =>
      PreferencesRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PreferencesRequest &&
        incomeTrackingEnabled == other.incomeTrackingEnabled;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, incomeTrackingEnabled.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PreferencesRequest')
          ..add('incomeTrackingEnabled', incomeTrackingEnabled))
        .toString();
  }
}

class PreferencesRequestBuilder
    implements Builder<PreferencesRequest, PreferencesRequestBuilder> {
  _$PreferencesRequest? _$v;

  bool? _incomeTrackingEnabled;
  bool? get incomeTrackingEnabled => _$this._incomeTrackingEnabled;
  set incomeTrackingEnabled(bool? incomeTrackingEnabled) =>
      _$this._incomeTrackingEnabled = incomeTrackingEnabled;

  PreferencesRequestBuilder() {
    PreferencesRequest._defaults(this);
  }

  PreferencesRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _incomeTrackingEnabled = $v.incomeTrackingEnabled;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PreferencesRequest other) {
    _$v = other as _$PreferencesRequest;
  }

  @override
  void update(void Function(PreferencesRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PreferencesRequest build() => _build();

  _$PreferencesRequest _build() {
    final _$result = _$v ??
        _$PreferencesRequest._(
          incomeTrackingEnabled: BuiltValueNullFieldError.checkNotNull(
              incomeTrackingEnabled,
              r'PreferencesRequest',
              'incomeTrackingEnabled'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
