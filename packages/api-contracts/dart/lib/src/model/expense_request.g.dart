// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ExpenseRequestPaymentMethodEnum _$expenseRequestPaymentMethodEnum_CREDIT =
    const ExpenseRequestPaymentMethodEnum._('CREDIT');
const ExpenseRequestPaymentMethodEnum _$expenseRequestPaymentMethodEnum_DEBIT =
    const ExpenseRequestPaymentMethodEnum._('DEBIT');
const ExpenseRequestPaymentMethodEnum _$expenseRequestPaymentMethodEnum_PIX =
    const ExpenseRequestPaymentMethodEnum._('PIX');
const ExpenseRequestPaymentMethodEnum _$expenseRequestPaymentMethodEnum_CASH =
    const ExpenseRequestPaymentMethodEnum._('CASH');
const ExpenseRequestPaymentMethodEnum _$expenseRequestPaymentMethodEnum_OTHER =
    const ExpenseRequestPaymentMethodEnum._('OTHER');

ExpenseRequestPaymentMethodEnum _$expenseRequestPaymentMethodEnumValueOf(
    String name) {
  switch (name) {
    case 'CREDIT':
      return _$expenseRequestPaymentMethodEnum_CREDIT;
    case 'DEBIT':
      return _$expenseRequestPaymentMethodEnum_DEBIT;
    case 'PIX':
      return _$expenseRequestPaymentMethodEnum_PIX;
    case 'CASH':
      return _$expenseRequestPaymentMethodEnum_CASH;
    case 'OTHER':
      return _$expenseRequestPaymentMethodEnum_OTHER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ExpenseRequestPaymentMethodEnum>
    _$expenseRequestPaymentMethodEnumValues = BuiltSet<
        ExpenseRequestPaymentMethodEnum>(const <ExpenseRequestPaymentMethodEnum>[
  _$expenseRequestPaymentMethodEnum_CREDIT,
  _$expenseRequestPaymentMethodEnum_DEBIT,
  _$expenseRequestPaymentMethodEnum_PIX,
  _$expenseRequestPaymentMethodEnum_CASH,
  _$expenseRequestPaymentMethodEnum_OTHER,
]);

const ExpenseRequestScopeEnum _$expenseRequestScopeEnum_PERSONAL =
    const ExpenseRequestScopeEnum._('PERSONAL');
const ExpenseRequestScopeEnum _$expenseRequestScopeEnum_SHARED =
    const ExpenseRequestScopeEnum._('SHARED');

ExpenseRequestScopeEnum _$expenseRequestScopeEnumValueOf(String name) {
  switch (name) {
    case 'PERSONAL':
      return _$expenseRequestScopeEnum_PERSONAL;
    case 'SHARED':
      return _$expenseRequestScopeEnum_SHARED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ExpenseRequestScopeEnum> _$expenseRequestScopeEnumValues =
    BuiltSet<ExpenseRequestScopeEnum>(const <ExpenseRequestScopeEnum>[
  _$expenseRequestScopeEnum_PERSONAL,
  _$expenseRequestScopeEnum_SHARED,
]);

Serializer<ExpenseRequestPaymentMethodEnum>
    _$expenseRequestPaymentMethodEnumSerializer =
    _$ExpenseRequestPaymentMethodEnumSerializer();
Serializer<ExpenseRequestScopeEnum> _$expenseRequestScopeEnumSerializer =
    _$ExpenseRequestScopeEnumSerializer();

class _$ExpenseRequestPaymentMethodEnumSerializer
    implements PrimitiveSerializer<ExpenseRequestPaymentMethodEnum> {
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
  final Iterable<Type> types = const <Type>[ExpenseRequestPaymentMethodEnum];
  @override
  final String wireName = 'ExpenseRequestPaymentMethodEnum';

  @override
  Object serialize(
          Serializers serializers, ExpenseRequestPaymentMethodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ExpenseRequestPaymentMethodEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ExpenseRequestPaymentMethodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ExpenseRequestScopeEnumSerializer
    implements PrimitiveSerializer<ExpenseRequestScopeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PERSONAL': 'PERSONAL',
    'SHARED': 'SHARED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PERSONAL': 'PERSONAL',
    'SHARED': 'SHARED',
  };

  @override
  final Iterable<Type> types = const <Type>[ExpenseRequestScopeEnum];
  @override
  final String wireName = 'ExpenseRequestScopeEnum';

  @override
  Object serialize(Serializers serializers, ExpenseRequestScopeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ExpenseRequestScopeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ExpenseRequestScopeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ExpenseRequest extends ExpenseRequest {
  @override
  final int amountCents;
  @override
  final String categoryId;
  @override
  final Date date;
  @override
  final String description;
  @override
  final int installmentCount;
  @override
  final ExpenseRequestPaymentMethodEnum paymentMethod;
  @override
  final ExpenseRequestScopeEnum scope;

  factory _$ExpenseRequest([void Function(ExpenseRequestBuilder)? updates]) =>
      (ExpenseRequestBuilder()..update(updates))._build();

  _$ExpenseRequest._(
      {required this.amountCents,
      required this.categoryId,
      required this.date,
      required this.description,
      required this.installmentCount,
      required this.paymentMethod,
      required this.scope})
      : super._();
  @override
  ExpenseRequest rebuild(void Function(ExpenseRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ExpenseRequestBuilder toBuilder() => ExpenseRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ExpenseRequest &&
        amountCents == other.amountCents &&
        categoryId == other.categoryId &&
        date == other.date &&
        description == other.description &&
        installmentCount == other.installmentCount &&
        paymentMethod == other.paymentMethod &&
        scope == other.scope;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, categoryId.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, installmentCount.hashCode);
    _$hash = $jc(_$hash, paymentMethod.hashCode);
    _$hash = $jc(_$hash, scope.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ExpenseRequest')
          ..add('amountCents', amountCents)
          ..add('categoryId', categoryId)
          ..add('date', date)
          ..add('description', description)
          ..add('installmentCount', installmentCount)
          ..add('paymentMethod', paymentMethod)
          ..add('scope', scope))
        .toString();
  }
}

class ExpenseRequestBuilder
    implements Builder<ExpenseRequest, ExpenseRequestBuilder> {
  _$ExpenseRequest? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  String? _categoryId;
  String? get categoryId => _$this._categoryId;
  set categoryId(String? categoryId) => _$this._categoryId = categoryId;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  int? _installmentCount;
  int? get installmentCount => _$this._installmentCount;
  set installmentCount(int? installmentCount) =>
      _$this._installmentCount = installmentCount;

  ExpenseRequestPaymentMethodEnum? _paymentMethod;
  ExpenseRequestPaymentMethodEnum? get paymentMethod => _$this._paymentMethod;
  set paymentMethod(ExpenseRequestPaymentMethodEnum? paymentMethod) =>
      _$this._paymentMethod = paymentMethod;

  ExpenseRequestScopeEnum? _scope;
  ExpenseRequestScopeEnum? get scope => _$this._scope;
  set scope(ExpenseRequestScopeEnum? scope) => _$this._scope = scope;

  ExpenseRequestBuilder() {
    ExpenseRequest._defaults(this);
  }

  ExpenseRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _categoryId = $v.categoryId;
      _date = $v.date;
      _description = $v.description;
      _installmentCount = $v.installmentCount;
      _paymentMethod = $v.paymentMethod;
      _scope = $v.scope;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ExpenseRequest other) {
    _$v = other as _$ExpenseRequest;
  }

  @override
  void update(void Function(ExpenseRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ExpenseRequest build() => _build();

  _$ExpenseRequest _build() {
    final _$result = _$v ??
        _$ExpenseRequest._(
          amountCents: BuiltValueNullFieldError.checkNotNull(
              amountCents, r'ExpenseRequest', 'amountCents'),
          categoryId: BuiltValueNullFieldError.checkNotNull(
              categoryId, r'ExpenseRequest', 'categoryId'),
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'ExpenseRequest', 'date'),
          description: BuiltValueNullFieldError.checkNotNull(
              description, r'ExpenseRequest', 'description'),
          installmentCount: BuiltValueNullFieldError.checkNotNull(
              installmentCount, r'ExpenseRequest', 'installmentCount'),
          paymentMethod: BuiltValueNullFieldError.checkNotNull(
              paymentMethod, r'ExpenseRequest', 'paymentMethod'),
          scope: BuiltValueNullFieldError.checkNotNull(
              scope, r'ExpenseRequest', 'scope'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
