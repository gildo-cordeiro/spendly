// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ExpensePaymentMethodEnum _$expensePaymentMethodEnum_CREDIT =
    const ExpensePaymentMethodEnum._('CREDIT');
const ExpensePaymentMethodEnum _$expensePaymentMethodEnum_DEBIT =
    const ExpensePaymentMethodEnum._('DEBIT');
const ExpensePaymentMethodEnum _$expensePaymentMethodEnum_PIX =
    const ExpensePaymentMethodEnum._('PIX');
const ExpensePaymentMethodEnum _$expensePaymentMethodEnum_CASH =
    const ExpensePaymentMethodEnum._('CASH');
const ExpensePaymentMethodEnum _$expensePaymentMethodEnum_OTHER =
    const ExpensePaymentMethodEnum._('OTHER');

ExpensePaymentMethodEnum _$expensePaymentMethodEnumValueOf(String name) {
  switch (name) {
    case 'CREDIT':
      return _$expensePaymentMethodEnum_CREDIT;
    case 'DEBIT':
      return _$expensePaymentMethodEnum_DEBIT;
    case 'PIX':
      return _$expensePaymentMethodEnum_PIX;
    case 'CASH':
      return _$expensePaymentMethodEnum_CASH;
    case 'OTHER':
      return _$expensePaymentMethodEnum_OTHER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ExpensePaymentMethodEnum> _$expensePaymentMethodEnumValues =
    BuiltSet<ExpensePaymentMethodEnum>(const <ExpensePaymentMethodEnum>[
  _$expensePaymentMethodEnum_CREDIT,
  _$expensePaymentMethodEnum_DEBIT,
  _$expensePaymentMethodEnum_PIX,
  _$expensePaymentMethodEnum_CASH,
  _$expensePaymentMethodEnum_OTHER,
]);

const ExpenseScopeEnum _$expenseScopeEnum_PERSONAL =
    const ExpenseScopeEnum._('PERSONAL');
const ExpenseScopeEnum _$expenseScopeEnum_SHARED =
    const ExpenseScopeEnum._('SHARED');

ExpenseScopeEnum _$expenseScopeEnumValueOf(String name) {
  switch (name) {
    case 'PERSONAL':
      return _$expenseScopeEnum_PERSONAL;
    case 'SHARED':
      return _$expenseScopeEnum_SHARED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ExpenseScopeEnum> _$expenseScopeEnumValues =
    BuiltSet<ExpenseScopeEnum>(const <ExpenseScopeEnum>[
  _$expenseScopeEnum_PERSONAL,
  _$expenseScopeEnum_SHARED,
]);

Serializer<ExpensePaymentMethodEnum> _$expensePaymentMethodEnumSerializer =
    _$ExpensePaymentMethodEnumSerializer();
Serializer<ExpenseScopeEnum> _$expenseScopeEnumSerializer =
    _$ExpenseScopeEnumSerializer();

class _$ExpensePaymentMethodEnumSerializer
    implements PrimitiveSerializer<ExpensePaymentMethodEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'CREDIT': 'CREDIT',
    'DEBIT': 'DEBIT',
    'PIX': 'PIX',
    'CASH': 'CASH',
    'OTHER': 'OTHER',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'CREDIT': 'CREDIT',
    'DEBIT': 'DEBIT',
    'PIX': 'PIX',
    'CASH': 'CASH',
    'OTHER': 'OTHER',
  };

  @override
  final Iterable<Type> types = const <Type>[ExpensePaymentMethodEnum];
  @override
  final String wireName = 'ExpensePaymentMethodEnum';

  @override
  Object serialize(Serializers serializers, ExpensePaymentMethodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ExpensePaymentMethodEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ExpensePaymentMethodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ExpenseScopeEnumSerializer
    implements PrimitiveSerializer<ExpenseScopeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PERSONAL': 'PERSONAL',
    'SHARED': 'SHARED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PERSONAL': 'PERSONAL',
    'SHARED': 'SHARED',
  };

  @override
  final Iterable<Type> types = const <Type>[ExpenseScopeEnum];
  @override
  final String wireName = 'ExpenseScopeEnum';

  @override
  Object serialize(Serializers serializers, ExpenseScopeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ExpenseScopeEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ExpenseScopeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Expense extends Expense {
  @override
  final int amountCents;
  @override
  final Category category;
  @override
  final DateTime createdAt;
  @override
  final Date date;
  @override
  final String description;
  @override
  final String id;
  @override
  final int installmentCount;
  @override
  final BuiltList<Installment> installments;
  @override
  final ExpensePaymentMethodEnum paymentMethod;
  @override
  final ExpenseAuthor registeredBy;
  @override
  final ExpenseScopeEnum scope;

  factory _$Expense([void Function(ExpenseBuilder)? updates]) =>
      (ExpenseBuilder()..update(updates))._build();

  _$Expense._(
      {required this.amountCents,
      required this.category,
      required this.createdAt,
      required this.date,
      required this.description,
      required this.id,
      required this.installmentCount,
      required this.installments,
      required this.paymentMethod,
      required this.registeredBy,
      required this.scope})
      : super._();
  @override
  Expense rebuild(void Function(ExpenseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ExpenseBuilder toBuilder() => ExpenseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Expense &&
        amountCents == other.amountCents &&
        category == other.category &&
        createdAt == other.createdAt &&
        date == other.date &&
        description == other.description &&
        id == other.id &&
        installmentCount == other.installmentCount &&
        installments == other.installments &&
        paymentMethod == other.paymentMethod &&
        registeredBy == other.registeredBy &&
        scope == other.scope;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, installmentCount.hashCode);
    _$hash = $jc(_$hash, installments.hashCode);
    _$hash = $jc(_$hash, paymentMethod.hashCode);
    _$hash = $jc(_$hash, registeredBy.hashCode);
    _$hash = $jc(_$hash, scope.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Expense')
          ..add('amountCents', amountCents)
          ..add('category', category)
          ..add('createdAt', createdAt)
          ..add('date', date)
          ..add('description', description)
          ..add('id', id)
          ..add('installmentCount', installmentCount)
          ..add('installments', installments)
          ..add('paymentMethod', paymentMethod)
          ..add('registeredBy', registeredBy)
          ..add('scope', scope))
        .toString();
  }
}

class ExpenseBuilder implements Builder<Expense, ExpenseBuilder> {
  _$Expense? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  CategoryBuilder? _category;
  CategoryBuilder get category => _$this._category ??= CategoryBuilder();
  set category(CategoryBuilder? category) => _$this._category = category;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  int? _installmentCount;
  int? get installmentCount => _$this._installmentCount;
  set installmentCount(int? installmentCount) =>
      _$this._installmentCount = installmentCount;

  ListBuilder<Installment>? _installments;
  ListBuilder<Installment> get installments =>
      _$this._installments ??= ListBuilder<Installment>();
  set installments(ListBuilder<Installment>? installments) =>
      _$this._installments = installments;

  ExpensePaymentMethodEnum? _paymentMethod;
  ExpensePaymentMethodEnum? get paymentMethod => _$this._paymentMethod;
  set paymentMethod(ExpensePaymentMethodEnum? paymentMethod) =>
      _$this._paymentMethod = paymentMethod;

  ExpenseAuthorBuilder? _registeredBy;
  ExpenseAuthorBuilder get registeredBy =>
      _$this._registeredBy ??= ExpenseAuthorBuilder();
  set registeredBy(ExpenseAuthorBuilder? registeredBy) =>
      _$this._registeredBy = registeredBy;

  ExpenseScopeEnum? _scope;
  ExpenseScopeEnum? get scope => _$this._scope;
  set scope(ExpenseScopeEnum? scope) => _$this._scope = scope;

  ExpenseBuilder() {
    Expense._defaults(this);
  }

  ExpenseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _category = $v.category.toBuilder();
      _createdAt = $v.createdAt;
      _date = $v.date;
      _description = $v.description;
      _id = $v.id;
      _installmentCount = $v.installmentCount;
      _installments = $v.installments.toBuilder();
      _paymentMethod = $v.paymentMethod;
      _registeredBy = $v.registeredBy.toBuilder();
      _scope = $v.scope;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Expense other) {
    _$v = other as _$Expense;
  }

  @override
  void update(void Function(ExpenseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Expense build() => _build();

  _$Expense _build() {
    _$Expense _$result;
    try {
      _$result = _$v ??
          _$Expense._(
            amountCents: BuiltValueNullFieldError.checkNotNull(
                amountCents, r'Expense', 'amountCents'),
            category: category.build(),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'Expense', 'createdAt'),
            date:
                BuiltValueNullFieldError.checkNotNull(date, r'Expense', 'date'),
            description: BuiltValueNullFieldError.checkNotNull(
                description, r'Expense', 'description'),
            id: BuiltValueNullFieldError.checkNotNull(id, r'Expense', 'id'),
            installmentCount: BuiltValueNullFieldError.checkNotNull(
                installmentCount, r'Expense', 'installmentCount'),
            installments: installments.build(),
            paymentMethod: BuiltValueNullFieldError.checkNotNull(
                paymentMethod, r'Expense', 'paymentMethod'),
            registeredBy: registeredBy.build(),
            scope: BuiltValueNullFieldError.checkNotNull(
                scope, r'Expense', 'scope'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'category';
        category.build();

        _$failedField = 'installments';
        installments.build();

        _$failedField = 'registeredBy';
        registeredBy.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Expense', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
