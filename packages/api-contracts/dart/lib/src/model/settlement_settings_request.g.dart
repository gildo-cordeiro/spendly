// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_settings_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SettlementSettingsRequest extends SettlementSettingsRequest {
  @override
  final bool enabled;
  @override
  final SettlementSplitRequest? split;

  factory _$SettlementSettingsRequest(
          [void Function(SettlementSettingsRequestBuilder)? updates]) =>
      (SettlementSettingsRequestBuilder()..update(updates))._build();

  _$SettlementSettingsRequest._({required this.enabled, this.split})
      : super._();
  @override
  SettlementSettingsRequest rebuild(
          void Function(SettlementSettingsRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SettlementSettingsRequestBuilder toBuilder() =>
      SettlementSettingsRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SettlementSettingsRequest &&
        enabled == other.enabled &&
        split == other.split;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jc(_$hash, split.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SettlementSettingsRequest')
          ..add('enabled', enabled)
          ..add('split', split))
        .toString();
  }
}

class SettlementSettingsRequestBuilder
    implements
        Builder<SettlementSettingsRequest, SettlementSettingsRequestBuilder> {
  _$SettlementSettingsRequest? _$v;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  SettlementSplitRequestBuilder? _split;
  SettlementSplitRequestBuilder get split =>
      _$this._split ??= SettlementSplitRequestBuilder();
  set split(SettlementSplitRequestBuilder? split) => _$this._split = split;

  SettlementSettingsRequestBuilder() {
    SettlementSettingsRequest._defaults(this);
  }

  SettlementSettingsRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enabled = $v.enabled;
      _split = $v.split?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SettlementSettingsRequest other) {
    _$v = other as _$SettlementSettingsRequest;
  }

  @override
  void update(void Function(SettlementSettingsRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SettlementSettingsRequest build() => _build();

  _$SettlementSettingsRequest _build() {
    _$SettlementSettingsRequest _$result;
    try {
      _$result = _$v ??
          _$SettlementSettingsRequest._(
            enabled: BuiltValueNullFieldError.checkNotNull(
                enabled, r'SettlementSettingsRequest', 'enabled'),
            split: _split?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'split';
        _split?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SettlementSettingsRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
