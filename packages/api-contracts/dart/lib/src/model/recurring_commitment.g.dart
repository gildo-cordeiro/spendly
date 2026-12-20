// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_commitment.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RecurringCommitment extends RecurringCommitment {
  @override
  final int amountCents;
  @override
  final Category category;
  @override
  final String description;
  @override
  final Date dueDate;
  @override
  final String id;

  factory _$RecurringCommitment(
          [void Function(RecurringCommitmentBuilder)? updates]) =>
      (RecurringCommitmentBuilder()..update(updates))._build();

  _$RecurringCommitment._(
      {required this.amountCents,
      required this.category,
      required this.description,
      required this.dueDate,
      required this.id})
      : super._();
  @override
  RecurringCommitment rebuild(
          void Function(RecurringCommitmentBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecurringCommitmentBuilder toBuilder() =>
      RecurringCommitmentBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecurringCommitment &&
        amountCents == other.amountCents &&
        category == other.category &&
        description == other.description &&
        dueDate == other.dueDate &&
        id == other.id;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, dueDate.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecurringCommitment')
          ..add('amountCents', amountCents)
          ..add('category', category)
          ..add('description', description)
          ..add('dueDate', dueDate)
          ..add('id', id))
        .toString();
  }
}

class RecurringCommitmentBuilder
    implements Builder<RecurringCommitment, RecurringCommitmentBuilder> {
  _$RecurringCommitment? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  CategoryBuilder? _category;
  CategoryBuilder get category => _$this._category ??= CategoryBuilder();
  set category(CategoryBuilder? category) => _$this._category = category;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  Date? _dueDate;
  Date? get dueDate => _$this._dueDate;
  set dueDate(Date? dueDate) => _$this._dueDate = dueDate;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  RecurringCommitmentBuilder() {
    RecurringCommitment._defaults(this);
  }

  RecurringCommitmentBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _category = $v.category.toBuilder();
      _description = $v.description;
      _dueDate = $v.dueDate;
      _id = $v.id;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecurringCommitment other) {
    _$v = other as _$RecurringCommitment;
  }

  @override
  void update(void Function(RecurringCommitmentBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecurringCommitment build() => _build();

  _$RecurringCommitment _build() {
    _$RecurringCommitment _$result;
    try {
      _$result = _$v ??
          _$RecurringCommitment._(
            amountCents: BuiltValueNullFieldError.checkNotNull(
                amountCents, r'RecurringCommitment', 'amountCents'),
            category: category.build(),
            description: BuiltValueNullFieldError.checkNotNull(
                description, r'RecurringCommitment', 'description'),
            dueDate: BuiltValueNullFieldError.checkNotNull(
                dueDate, r'RecurringCommitment', 'dueDate'),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'RecurringCommitment', 'id'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'category';
        category.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RecurringCommitment', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
