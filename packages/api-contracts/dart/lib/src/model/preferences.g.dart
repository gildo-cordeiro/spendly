// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preferences.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Preferences extends Preferences {
  @override
  final bool incomeTrackingEnabled;

  factory _$Preferences([void Function(PreferencesBuilder)? updates]) =>
      (PreferencesBuilder()..update(updates))._build();

  _$Preferences._({required this.incomeTrackingEnabled}) : super._();
  @override
  Preferences rebuild(void Function(PreferencesBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PreferencesBuilder toBuilder() => PreferencesBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Preferences &&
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
    return (newBuiltValueToStringHelper(r'Preferences')
          ..add('incomeTrackingEnabled', incomeTrackingEnabled))
        .toString();
  }
}

class PreferencesBuilder implements Builder<Preferences, PreferencesBuilder> {
  _$Preferences? _$v;

  bool? _incomeTrackingEnabled;
  bool? get incomeTrackingEnabled => _$this._incomeTrackingEnabled;
  set incomeTrackingEnabled(bool? incomeTrackingEnabled) =>
      _$this._incomeTrackingEnabled = incomeTrackingEnabled;

  PreferencesBuilder() {
    Preferences._defaults(this);
  }

  PreferencesBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _incomeTrackingEnabled = $v.incomeTrackingEnabled;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Preferences other) {
    _$v = other as _$Preferences;
  }

  @override
  void update(void Function(PreferencesBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Preferences build() => _build();

  _$Preferences _build() {
    final _$result = _$v ??
        _$Preferences._(
          incomeTrackingEnabled: BuiltValueNullFieldError.checkNotNull(
              incomeTrackingEnabled, r'Preferences', 'incomeTrackingEnabled'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
