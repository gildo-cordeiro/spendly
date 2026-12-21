// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monthly_plan.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MonthlyPlan extends MonthlyPlan {
  @override
  final BuiltList<GroupIndicator> groups;
  @override
  final int incomeCents;
  @override
  final String month;
  @override
  final int spendingCeilingCents;
  @override
  final int unclassifiedCents;

  factory _$MonthlyPlan([void Function(MonthlyPlanBuilder)? updates]) =>
      (MonthlyPlanBuilder()..update(updates))._build();

  _$MonthlyPlan._(
      {required this.groups,
      required this.incomeCents,
      required this.month,
      required this.spendingCeilingCents,
      required this.unclassifiedCents})
      : super._();
  @override
  MonthlyPlan rebuild(void Function(MonthlyPlanBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MonthlyPlanBuilder toBuilder() => MonthlyPlanBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MonthlyPlan &&
        groups == other.groups &&
        incomeCents == other.incomeCents &&
        month == other.month &&
        spendingCeilingCents == other.spendingCeilingCents &&
        unclassifiedCents == other.unclassifiedCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, groups.hashCode);
    _$hash = $jc(_$hash, incomeCents.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, spendingCeilingCents.hashCode);
    _$hash = $jc(_$hash, unclassifiedCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MonthlyPlan')
          ..add('groups', groups)
          ..add('incomeCents', incomeCents)
          ..add('month', month)
          ..add('spendingCeilingCents', spendingCeilingCents)
          ..add('unclassifiedCents', unclassifiedCents))
        .toString();
  }
}

class MonthlyPlanBuilder implements Builder<MonthlyPlan, MonthlyPlanBuilder> {
  _$MonthlyPlan? _$v;

  ListBuilder<GroupIndicator>? _groups;
  ListBuilder<GroupIndicator> get groups =>
      _$this._groups ??= ListBuilder<GroupIndicator>();
  set groups(ListBuilder<GroupIndicator>? groups) => _$this._groups = groups;

  int? _incomeCents;
  int? get incomeCents => _$this._incomeCents;
  set incomeCents(int? incomeCents) => _$this._incomeCents = incomeCents;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  int? _spendingCeilingCents;
  int? get spendingCeilingCents => _$this._spendingCeilingCents;
  set spendingCeilingCents(int? spendingCeilingCents) =>
      _$this._spendingCeilingCents = spendingCeilingCents;

  int? _unclassifiedCents;
  int? get unclassifiedCents => _$this._unclassifiedCents;
  set unclassifiedCents(int? unclassifiedCents) =>
      _$this._unclassifiedCents = unclassifiedCents;

  MonthlyPlanBuilder() {
    MonthlyPlan._defaults(this);
  }

  MonthlyPlanBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _groups = $v.groups.toBuilder();
      _incomeCents = $v.incomeCents;
      _month = $v.month;
      _spendingCeilingCents = $v.spendingCeilingCents;
      _unclassifiedCents = $v.unclassifiedCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MonthlyPlan other) {
    _$v = other as _$MonthlyPlan;
  }

  @override
  void update(void Function(MonthlyPlanBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MonthlyPlan build() => _build();

  _$MonthlyPlan _build() {
    _$MonthlyPlan _$result;
    try {
      _$result = _$v ??
          _$MonthlyPlan._(
            groups: groups.build(),
            incomeCents: BuiltValueNullFieldError.checkNotNull(
                incomeCents, r'MonthlyPlan', 'incomeCents'),
            month: BuiltValueNullFieldError.checkNotNull(
                month, r'MonthlyPlan', 'month'),
            spendingCeilingCents: BuiltValueNullFieldError.checkNotNull(
                spendingCeilingCents, r'MonthlyPlan', 'spendingCeilingCents'),
            unclassifiedCents: BuiltValueNullFieldError.checkNotNull(
                unclassifiedCents, r'MonthlyPlan', 'unclassifiedCents'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'groups';
        groups.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MonthlyPlan', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
