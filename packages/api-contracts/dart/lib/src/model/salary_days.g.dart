// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'salary_days.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SalaryDays extends SalaryDays {
  @override
  final BuiltList<int> days;
  @override
  final BuiltList<SalarySuggestion> suggestions;

  factory _$SalaryDays([void Function(SalaryDaysBuilder)? updates]) =>
      (SalaryDaysBuilder()..update(updates))._build();

  _$SalaryDays._({required this.days, required this.suggestions}) : super._();
  @override
  SalaryDays rebuild(void Function(SalaryDaysBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SalaryDaysBuilder toBuilder() => SalaryDaysBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SalaryDays &&
        days == other.days &&
        suggestions == other.suggestions;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, days.hashCode);
    _$hash = $jc(_$hash, suggestions.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SalaryDays')
          ..add('days', days)
          ..add('suggestions', suggestions))
        .toString();
  }
}

class SalaryDaysBuilder implements Builder<SalaryDays, SalaryDaysBuilder> {
  _$SalaryDays? _$v;

  ListBuilder<int>? _days;
  ListBuilder<int> get days => _$this._days ??= ListBuilder<int>();
  set days(ListBuilder<int>? days) => _$this._days = days;

  ListBuilder<SalarySuggestion>? _suggestions;
  ListBuilder<SalarySuggestion> get suggestions =>
      _$this._suggestions ??= ListBuilder<SalarySuggestion>();
  set suggestions(ListBuilder<SalarySuggestion>? suggestions) =>
      _$this._suggestions = suggestions;

  SalaryDaysBuilder() {
    SalaryDays._defaults(this);
  }

  SalaryDaysBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _days = $v.days.toBuilder();
      _suggestions = $v.suggestions.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SalaryDays other) {
    _$v = other as _$SalaryDays;
  }

  @override
  void update(void Function(SalaryDaysBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SalaryDays build() => _build();

  _$SalaryDays _build() {
    _$SalaryDays _$result;
    try {
      _$result = _$v ??
          _$SalaryDays._(
            days: days.build(),
            suggestions: suggestions.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'days';
        days.build();
        _$failedField = 'suggestions';
        suggestions.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SalaryDays', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
