// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_problem.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ApiProblem extends ApiProblem {
  @override
  final ErrorCode code;
  @override
  final String? detail;
  @override
  final BuiltList<FieldViolation>? errors;
  @override
  final String? instance;
  @override
  final int status;
  @override
  final String title;
  @override
  final String type;

  factory _$ApiProblem([void Function(ApiProblemBuilder)? updates]) =>
      (ApiProblemBuilder()..update(updates))._build();

  _$ApiProblem._(
      {required this.code,
      this.detail,
      this.errors,
      this.instance,
      required this.status,
      required this.title,
      required this.type})
      : super._();
  @override
  ApiProblem rebuild(void Function(ApiProblemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ApiProblemBuilder toBuilder() => ApiProblemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ApiProblem &&
        code == other.code &&
        detail == other.detail &&
        errors == other.errors &&
        instance == other.instance &&
        status == other.status &&
        title == other.title &&
        type == other.type;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, detail.hashCode);
    _$hash = $jc(_$hash, errors.hashCode);
    _$hash = $jc(_$hash, instance.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ApiProblem')
          ..add('code', code)
          ..add('detail', detail)
          ..add('errors', errors)
          ..add('instance', instance)
          ..add('status', status)
          ..add('title', title)
          ..add('type', type))
        .toString();
  }
}

class ApiProblemBuilder implements Builder<ApiProblem, ApiProblemBuilder> {
  _$ApiProblem? _$v;

  ErrorCode? _code;
  ErrorCode? get code => _$this._code;
  set code(ErrorCode? code) => _$this._code = code;

  String? _detail;
  String? get detail => _$this._detail;
  set detail(String? detail) => _$this._detail = detail;

  ListBuilder<FieldViolation>? _errors;
  ListBuilder<FieldViolation> get errors =>
      _$this._errors ??= ListBuilder<FieldViolation>();
  set errors(ListBuilder<FieldViolation>? errors) => _$this._errors = errors;

  String? _instance;
  String? get instance => _$this._instance;
  set instance(String? instance) => _$this._instance = instance;

  int? _status;
  int? get status => _$this._status;
  set status(int? status) => _$this._status = status;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  String? _type;
  String? get type => _$this._type;
  set type(String? type) => _$this._type = type;

  ApiProblemBuilder() {
    ApiProblem._defaults(this);
  }

  ApiProblemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _detail = $v.detail;
      _errors = $v.errors?.toBuilder();
      _instance = $v.instance;
      _status = $v.status;
      _title = $v.title;
      _type = $v.type;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ApiProblem other) {
    _$v = other as _$ApiProblem;
  }

  @override
  void update(void Function(ApiProblemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ApiProblem build() => _build();

  _$ApiProblem _build() {
    _$ApiProblem _$result;
    try {
      _$result = _$v ??
          _$ApiProblem._(
            code: BuiltValueNullFieldError.checkNotNull(
                code, r'ApiProblem', 'code'),
            detail: detail,
            errors: _errors?.build(),
            instance: instance,
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'ApiProblem', 'status'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'ApiProblem', 'title'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'ApiProblem', 'type'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'errors';
        _errors?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ApiProblem', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
