// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'field_violation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FieldViolation extends FieldViolation {
  @override
  final String? field;
  @override
  final String message;

  factory _$FieldViolation([void Function(FieldViolationBuilder)? updates]) =>
      (FieldViolationBuilder()..update(updates))._build();

  _$FieldViolation._({this.field, required this.message}) : super._();
  @override
  FieldViolation rebuild(void Function(FieldViolationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FieldViolationBuilder toBuilder() => FieldViolationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FieldViolation &&
        field == other.field &&
        message == other.message;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, field.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FieldViolation')
          ..add('field', field)
          ..add('message', message))
        .toString();
  }
}

class FieldViolationBuilder
    implements Builder<FieldViolation, FieldViolationBuilder> {
  _$FieldViolation? _$v;

  String? _field;
  String? get field => _$this._field;
  set field(String? field) => _$this._field = field;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  FieldViolationBuilder() {
    FieldViolation._defaults(this);
  }

  FieldViolationBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _field = $v.field;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FieldViolation other) {
    _$v = other as _$FieldViolation;
  }

  @override
  void update(void Function(FieldViolationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FieldViolation build() => _build();

  _$FieldViolation _build() {
    final _$result = _$v ??
        _$FieldViolation._(
          field: field,
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'FieldViolation', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
