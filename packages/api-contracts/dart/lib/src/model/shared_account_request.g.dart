// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_account_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SharedAccountRequest extends SharedAccountRequest {
  @override
  final String name;

  factory _$SharedAccountRequest(
          [void Function(SharedAccountRequestBuilder)? updates]) =>
      (SharedAccountRequestBuilder()..update(updates))._build();

  _$SharedAccountRequest._({required this.name}) : super._();
  @override
  SharedAccountRequest rebuild(
          void Function(SharedAccountRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SharedAccountRequestBuilder toBuilder() =>
      SharedAccountRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SharedAccountRequest && name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SharedAccountRequest')
          ..add('name', name))
        .toString();
  }
}

class SharedAccountRequestBuilder
    implements Builder<SharedAccountRequest, SharedAccountRequestBuilder> {
  _$SharedAccountRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  SharedAccountRequestBuilder() {
    SharedAccountRequest._defaults(this);
  }

  SharedAccountRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SharedAccountRequest other) {
    _$v = other as _$SharedAccountRequest;
  }

  @override
  void update(void Function(SharedAccountRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SharedAccountRequest build() => _build();

  _$SharedAccountRequest _build() {
    final _$result = _$v ??
        _$SharedAccountRequest._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'SharedAccountRequest', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
