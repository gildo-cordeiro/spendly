// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'salary_suggestion.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SalarySuggestion extends SalarySuggestion {
  @override
  final int amountCents;
  @override
  final int day;
  @override
  final String description;
  @override
  final bool used;

  factory _$SalarySuggestion(
          [void Function(SalarySuggestionBuilder)? updates]) =>
      (SalarySuggestionBuilder()..update(updates))._build();

  _$SalarySuggestion._(
      {required this.amountCents,
      required this.day,
      required this.description,
      required this.used})
      : super._();
  @override
  SalarySuggestion rebuild(void Function(SalarySuggestionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SalarySuggestionBuilder toBuilder() =>
      SalarySuggestionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SalarySuggestion &&
        amountCents == other.amountCents &&
        day == other.day &&
        description == other.description &&
        used == other.used;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, day.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, used.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SalarySuggestion')
          ..add('amountCents', amountCents)
          ..add('day', day)
          ..add('description', description)
          ..add('used', used))
        .toString();
  }
}

class SalarySuggestionBuilder
    implements Builder<SalarySuggestion, SalarySuggestionBuilder> {
  _$SalarySuggestion? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  int? _day;
  int? get day => _$this._day;
  set day(int? day) => _$this._day = day;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  bool? _used;
  bool? get used => _$this._used;
  set used(bool? used) => _$this._used = used;

  SalarySuggestionBuilder() {
    SalarySuggestion._defaults(this);
  }

  SalarySuggestionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _day = $v.day;
      _description = $v.description;
      _used = $v.used;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SalarySuggestion other) {
    _$v = other as _$SalarySuggestion;
  }

  @override
  void update(void Function(SalarySuggestionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SalarySuggestion build() => _build();

  _$SalarySuggestion _build() {
    final _$result = _$v ??
        _$SalarySuggestion._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'SalarySuggestion', 'amountCents'),
          day: BuiltValueNullFieldError.checkNotNull(
              day, r'SalarySuggestion', 'day'),
          description: BuiltValueNullFieldError.checkNotNull(
              description, r'SalarySuggestion', 'description'),
          used: BuiltValueNullFieldError.checkNotNull(
              used, r'SalarySuggestion', 'used'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
