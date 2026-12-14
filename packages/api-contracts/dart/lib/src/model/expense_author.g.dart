// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_author.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ExpenseAuthor extends ExpenseAuthor {
  @override
  final String id;
  @override
  final String name;

  factory _$ExpenseAuthor([void Function(ExpenseAuthorBuilder)? updates]) =>
      (ExpenseAuthorBuilder()..update(updates))._build();

  _$ExpenseAuthor._({required this.id, required this.name}) : super._();
  @override
  ExpenseAuthor rebuild(void Function(ExpenseAuthorBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ExpenseAuthorBuilder toBuilder() => ExpenseAuthorBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ExpenseAuthor && id == other.id && name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ExpenseAuthor')
          ..add('id', id)
          ..add('name', name))
        .toString();
  }
}

class ExpenseAuthorBuilder
    implements Builder<ExpenseAuthor, ExpenseAuthorBuilder> {
  _$ExpenseAuthor? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  ExpenseAuthorBuilder() {
    ExpenseAuthor._defaults(this);
  }

  ExpenseAuthorBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ExpenseAuthor other) {
    _$v = other as _$ExpenseAuthor;
  }

  @override
  void update(void Function(ExpenseAuthorBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ExpenseAuthor build() => _build();

  _$ExpenseAuthor _build() {
    final _$result = _$v ??
        _$ExpenseAuthor._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'ExpenseAuthor', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'ExpenseAuthor', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
