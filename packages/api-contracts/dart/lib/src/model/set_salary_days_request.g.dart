// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_salary_days_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SetSalaryDaysRequest extends SetSalaryDaysRequest {
  @override
  final BuiltList<int> days;

  factory _$SetSalaryDaysRequest(
          [void Function(SetSalaryDaysRequestBuilder)? updates]) =>
      (SetSalaryDaysRequestBuilder()..update(updates))._build();

  _$SetSalaryDaysRequest._({required this.days}) : super._();
  @override
  SetSalaryDaysRequest rebuild(
          void Function(SetSalaryDaysRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SetSalaryDaysRequestBuilder toBuilder() =>
      SetSalaryDaysRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SetSalaryDaysRequest && days == other.days;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, days.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SetSalaryDaysRequest')
          ..add('days', days))
        .toString();
  }
}

class SetSalaryDaysRequestBuilder
    implements Builder<SetSalaryDaysRequest, SetSalaryDaysRequestBuilder> {
  _$SetSalaryDaysRequest? _$v;

  ListBuilder<int>? _days;
  ListBuilder<int> get days => _$this._days ??= ListBuilder<int>();
  set days(ListBuilder<int>? days) => _$this._days = days;

  SetSalaryDaysRequestBuilder() {
    SetSalaryDaysRequest._defaults(this);
  }

  SetSalaryDaysRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _days = $v.days.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SetSalaryDaysRequest other) {
    _$v = other as _$SetSalaryDaysRequest;
  }

  @override
  void update(void Function(SetSalaryDaysRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SetSalaryDaysRequest build() => _build();

  _$SetSalaryDaysRequest _build() {
    _$SetSalaryDaysRequest _$result;
    try {
      _$result = _$v ??
          _$SetSalaryDaysRequest._(
            days: days.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'days';
        days.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SetSalaryDaysRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
