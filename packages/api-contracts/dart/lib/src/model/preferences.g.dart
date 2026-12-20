// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preferences.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Preferences extends Preferences {
  @override
  final bool incomeTrackingEnabled;
  @override
  final MascotPreference? mascot;

  factory _$Preferences([void Function(PreferencesBuilder)? updates]) =>
      (PreferencesBuilder()..update(updates))._build();

  _$Preferences._({required this.incomeTrackingEnabled, this.mascot})
      : super._();
  @override
  Preferences rebuild(void Function(PreferencesBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PreferencesBuilder toBuilder() => PreferencesBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Preferences &&
        incomeTrackingEnabled == other.incomeTrackingEnabled &&
        mascot == other.mascot;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, incomeTrackingEnabled.hashCode);
    _$hash = $jc(_$hash, mascot.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Preferences')
          ..add('incomeTrackingEnabled', incomeTrackingEnabled)
          ..add('mascot', mascot))
        .toString();
  }
}

class PreferencesBuilder implements Builder<Preferences, PreferencesBuilder> {
  _$Preferences? _$v;

  bool? _incomeTrackingEnabled;
  bool? get incomeTrackingEnabled => _$this._incomeTrackingEnabled;
  set incomeTrackingEnabled(bool? incomeTrackingEnabled) =>
      _$this._incomeTrackingEnabled = incomeTrackingEnabled;

  MascotPreferenceBuilder? _mascot;
  MascotPreferenceBuilder get mascot =>
      _$this._mascot ??= MascotPreferenceBuilder();
  set mascot(MascotPreferenceBuilder? mascot) => _$this._mascot = mascot;

  PreferencesBuilder() {
    Preferences._defaults(this);
  }

  PreferencesBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _incomeTrackingEnabled = $v.incomeTrackingEnabled;
      _mascot = $v.mascot?.toBuilder();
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
    _$Preferences _$result;
    try {
      _$result = _$v ??
          _$Preferences._(
            incomeTrackingEnabled: BuiltValueNullFieldError.checkNotNull(
                incomeTrackingEnabled, r'Preferences', 'incomeTrackingEnabled'),
            mascot: _mascot?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'mascot';
        _mascot?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Preferences', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
