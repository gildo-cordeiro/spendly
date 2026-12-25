// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Settlement extends Settlement {
  @override
  final SettlementPerson? creditor;
  @override
  final SettlementPerson? debtor;
  @override
  final bool enabled;
  @override
  final BuiltList<SettlementExpense> expenses;
  @override
  final BuiltList<SettlementMember> members;
  @override
  final String month;
  @override
  final int owedCents;
  @override
  final BuiltList<SettlementPayment> payments;
  @override
  final BuiltList<SettlementPerson> people;
  @override
  final SettlementRule rule;
  @override
  final int totalCents;

  factory _$Settlement([void Function(SettlementBuilder)? updates]) =>
      (SettlementBuilder()..update(updates))._build();

  _$Settlement._(
      {this.creditor,
      this.debtor,
      required this.enabled,
      required this.expenses,
      required this.members,
      required this.month,
      required this.owedCents,
      required this.payments,
      required this.people,
      required this.rule,
      required this.totalCents})
      : super._();
  @override
  Settlement rebuild(void Function(SettlementBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SettlementBuilder toBuilder() => SettlementBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Settlement &&
        creditor == other.creditor &&
        debtor == other.debtor &&
        enabled == other.enabled &&
        expenses == other.expenses &&
        members == other.members &&
        month == other.month &&
        owedCents == other.owedCents &&
        payments == other.payments &&
        people == other.people &&
        rule == other.rule &&
        totalCents == other.totalCents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, creditor.hashCode);
    _$hash = $jc(_$hash, debtor.hashCode);
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jc(_$hash, expenses.hashCode);
    _$hash = $jc(_$hash, members.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, owedCents.hashCode);
    _$hash = $jc(_$hash, payments.hashCode);
    _$hash = $jc(_$hash, people.hashCode);
    _$hash = $jc(_$hash, rule.hashCode);
    _$hash = $jc(_$hash, totalCents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Settlement')
          ..add('creditor', creditor)
          ..add('debtor', debtor)
          ..add('enabled', enabled)
          ..add('expenses', expenses)
          ..add('members', members)
          ..add('month', month)
          ..add('owedCents', owedCents)
          ..add('payments', payments)
          ..add('people', people)
          ..add('rule', rule)
          ..add('totalCents', totalCents))
        .toString();
  }
}

class SettlementBuilder implements Builder<Settlement, SettlementBuilder> {
  _$Settlement? _$v;

  SettlementPersonBuilder? _creditor;
  SettlementPersonBuilder get creditor =>
      _$this._creditor ??= SettlementPersonBuilder();
  set creditor(SettlementPersonBuilder? creditor) =>
      _$this._creditor = creditor;

  SettlementPersonBuilder? _debtor;
  SettlementPersonBuilder get debtor =>
      _$this._debtor ??= SettlementPersonBuilder();
  set debtor(SettlementPersonBuilder? debtor) => _$this._debtor = debtor;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  ListBuilder<SettlementExpense>? _expenses;
  ListBuilder<SettlementExpense> get expenses =>
      _$this._expenses ??= ListBuilder<SettlementExpense>();
  set expenses(ListBuilder<SettlementExpense>? expenses) =>
      _$this._expenses = expenses;

  ListBuilder<SettlementMember>? _members;
  ListBuilder<SettlementMember> get members =>
      _$this._members ??= ListBuilder<SettlementMember>();
  set members(ListBuilder<SettlementMember>? members) =>
      _$this._members = members;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  int? _owedCents;
  int? get owedCents => _$this._owedCents;
  set owedCents(int? owedCents) => _$this._owedCents = owedCents;

  ListBuilder<SettlementPayment>? _payments;
  ListBuilder<SettlementPayment> get payments =>
      _$this._payments ??= ListBuilder<SettlementPayment>();
  set payments(ListBuilder<SettlementPayment>? payments) =>
      _$this._payments = payments;

  ListBuilder<SettlementPerson>? _people;
  ListBuilder<SettlementPerson> get people =>
      _$this._people ??= ListBuilder<SettlementPerson>();
  set people(ListBuilder<SettlementPerson>? people) => _$this._people = people;

  SettlementRuleBuilder? _rule;
  SettlementRuleBuilder get rule => _$this._rule ??= SettlementRuleBuilder();
  set rule(SettlementRuleBuilder? rule) => _$this._rule = rule;

  int? _totalCents;
  int? get totalCents => _$this._totalCents;
  set totalCents(int? totalCents) => _$this._totalCents = totalCents;

  SettlementBuilder() {
    Settlement._defaults(this);
  }

  SettlementBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _creditor = $v.creditor?.toBuilder();
      _debtor = $v.debtor?.toBuilder();
      _enabled = $v.enabled;
      _expenses = $v.expenses.toBuilder();
      _members = $v.members.toBuilder();
      _month = $v.month;
      _owedCents = $v.owedCents;
      _payments = $v.payments.toBuilder();
      _people = $v.people.toBuilder();
      _rule = $v.rule.toBuilder();
      _totalCents = $v.totalCents;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Settlement other) {
    _$v = other as _$Settlement;
  }

  @override
  void update(void Function(SettlementBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Settlement build() => _build();

  _$Settlement _build() {
    _$Settlement _$result;
    try {
      _$result = _$v ??
          _$Settlement._(
            creditor: _creditor?.build(),
            debtor: _debtor?.build(),
            enabled: BuiltValueNullFieldError.checkNotNull(
                enabled, r'Settlement', 'enabled'),
            expenses: expenses.build(),
            members: members.build(),
            month: BuiltValueNullFieldError.checkNotNull(
                month, r'Settlement', 'month'),
            owedCents: BuiltValueNullFieldError.checkNotNull(
                owedCents, r'Settlement', 'owedCents'),
            payments: payments.build(),
            people: people.build(),
            rule: rule.build(),
            totalCents: BuiltValueNullFieldError.checkNotNull(
                totalCents, r'Settlement', 'totalCents'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'creditor';
        _creditor?.build();
        _$failedField = 'debtor';
        _debtor?.build();

        _$failedField = 'expenses';
        expenses.build();
        _$failedField = 'members';
        members.build();

        _$failedField = 'payments';
        payments.build();
        _$failedField = 'people';
        people.build();
        _$failedField = 'rule';
        rule.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Settlement', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
