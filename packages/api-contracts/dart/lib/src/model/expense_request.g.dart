// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ExpenseRequestAmountTypeEnum _$expenseRequestAmountTypeEnum_TOTAL =
    const ExpenseRequestAmountTypeEnum._('TOTAL');
const ExpenseRequestAmountTypeEnum _$expenseRequestAmountTypeEnum_INSTALLMENT =
    const ExpenseRequestAmountTypeEnum._('INSTALLMENT');

ExpenseRequestAmountTypeEnum _$expenseRequestAmountTypeEnumValueOf(
    String name) {
  switch (name) {
    case 'TOTAL':
      return _$expenseRequestAmountTypeEnum_TOTAL;
    case 'INSTALLMENT':
      return _$expenseRequestAmountTypeEnum_INSTALLMENT;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ExpenseRequestAmountTypeEnum>
    _$expenseRequestAmountTypeEnumValues =
    BuiltSet<ExpenseRequestAmountTypeEnum>(const <ExpenseRequestAmountTypeEnum>[
  _$expenseRequestAmountTypeEnum_TOTAL,
  _$expenseRequestAmountTypeEnum_INSTALLMENT,
]);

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

const ExpenseRequestRecurringScopeEnum _$expenseRequestRecurringScopeEnum_THIS =
    const ExpenseRequestRecurringScopeEnum._('THIS');
const ExpenseRequestRecurringScopeEnum
    _$expenseRequestRecurringScopeEnum_THIS_AND_FOLLOWING =
    const ExpenseRequestRecurringScopeEnum._('THIS_AND_FOLLOWING');

ExpenseRequestRecurringScopeEnum _$expenseRequestRecurringScopeEnumValueOf(
    String name) {
  switch (name) {
    case 'THIS':
      return _$expenseRequestRecurringScopeEnum_THIS;
    case 'THIS_AND_FOLLOWING':
      return _$expenseRequestRecurringScopeEnum_THIS_AND_FOLLOWING;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ExpenseRequestRecurringScopeEnum>
    _$expenseRequestRecurringScopeEnumValues = BuiltSet<
        ExpenseRequestRecurringScopeEnum>(const <ExpenseRequestRecurringScopeEnum>[
  _$expenseRequestRecurringScopeEnum_THIS,
  _$expenseRequestRecurringScopeEnum_THIS_AND_FOLLOWING,
]);

Serializer<ExpenseRequestAmountTypeEnum>
    _$expenseRequestAmountTypeEnumSerializer =
    _$ExpenseRequestAmountTypeEnumSerializer();
Serializer<ExpenseRequestPaymentMethodEnum>
    _$expenseRequestPaymentMethodEnumSerializer =
    _$ExpenseRequestPaymentMethodEnumSerializer();
Serializer<ExpenseRequestRecurringScopeEnum>
    _$expenseRequestRecurringScopeEnumSerializer =
    _$ExpenseRequestRecurringScopeEnumSerializer();

class _$ExpenseRequestAmountTypeEnumSerializer
    implements PrimitiveSerializer<ExpenseRequestAmountTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'TOTAL': 'TOTAL',
    'INSTALLMENT': 'INSTALLMENT',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'TOTAL': 'TOTAL',
    'INSTALLMENT': 'INSTALLMENT',
  };

  @override
  final Iterable<Type> types = const <Type>[ExpenseRequestAmountTypeEnum];
  @override
  final String wireName = 'ExpenseRequestAmountTypeEnum';

  @override
  Object serialize(Serializers serializers, ExpenseRequestAmountTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ExpenseRequestAmountTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ExpenseRequestAmountTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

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

class _$ExpenseRequestRecurringScopeEnumSerializer
    implements PrimitiveSerializer<ExpenseRequestRecurringScopeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'THIS': 'THIS',
    'THIS_AND_FOLLOWING': 'THIS_AND_FOLLOWING',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'THIS': 'THIS',
    'THIS_AND_FOLLOWING': 'THIS_AND_FOLLOWING',
  };

  @override
  final Iterable<Type> types = const <Type>[ExpenseRequestRecurringScopeEnum];
  @override
  final String wireName = 'ExpenseRequestRecurringScopeEnum';

  @override
  Object serialize(
          Serializers serializers, ExpenseRequestRecurringScopeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ExpenseRequestRecurringScopeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ExpenseRequestRecurringScopeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ExpenseRequest extends ExpenseRequest {
  @override
  final int amountCents;
  @override
  final ExpenseRequestAmountTypeEnum? amountType;
  @override
  final String? cardId;
  @override
  final String categoryId;
  @override
  final Date date;
  @override
  final String description;
  @override
  final int? firstInstallmentNumber;
  @override
  final int installmentCount;
  @override
  final String? note;
  @override
  final bool? paid;
  @override
  final String? paidBy;
  @override
  final ExpenseRequestPaymentMethodEnum paymentMethod;
  @override
  final bool? recurring;
  @override
  final ExpenseRequestRecurringScopeEnum? recurringScope;
  @override
  final String? recurringUntil;

  factory _$ExpenseRequest([void Function(ExpenseRequestBuilder)? updates]) =>
      (ExpenseRequestBuilder()..update(updates))._build();

  _$ExpenseRequest._(
      {required this.amountCents,
      this.amountType,
      this.cardId,
      required this.categoryId,
      required this.date,
      required this.description,
      this.firstInstallmentNumber,
      required this.installmentCount,
      this.note,
      this.paid,
      this.paidBy,
      required this.paymentMethod,
      this.recurring,
      this.recurringScope,
      this.recurringUntil})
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
        amountType == other.amountType &&
        cardId == other.cardId &&
        categoryId == other.categoryId &&
        date == other.date &&
        description == other.description &&
        firstInstallmentNumber == other.firstInstallmentNumber &&
        installmentCount == other.installmentCount &&
        note == other.note &&
        paid == other.paid &&
        paidBy == other.paidBy &&
        paymentMethod == other.paymentMethod &&
        recurring == other.recurring &&
        recurringScope == other.recurringScope &&
        recurringUntil == other.recurringUntil;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, amountType.hashCode);
    _$hash = $jc(_$hash, cardId.hashCode);
    _$hash = $jc(_$hash, categoryId.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, firstInstallmentNumber.hashCode);
    _$hash = $jc(_$hash, installmentCount.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, paid.hashCode);
    _$hash = $jc(_$hash, paidBy.hashCode);
    _$hash = $jc(_$hash, paymentMethod.hashCode);
    _$hash = $jc(_$hash, recurring.hashCode);
    _$hash = $jc(_$hash, recurringScope.hashCode);
    _$hash = $jc(_$hash, recurringUntil.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ExpenseRequest')
          ..add('amountCents', amountCents)
          ..add('amountType', amountType)
          ..add('cardId', cardId)
          ..add('categoryId', categoryId)
          ..add('date', date)
          ..add('description', description)
          ..add('firstInstallmentNumber', firstInstallmentNumber)
          ..add('installmentCount', installmentCount)
          ..add('note', note)
          ..add('paid', paid)
          ..add('paidBy', paidBy)
          ..add('paymentMethod', paymentMethod)
          ..add('recurring', recurring)
          ..add('recurringScope', recurringScope)
          ..add('recurringUntil', recurringUntil))
        .toString();
  }
}

class ExpenseRequestBuilder
    implements Builder<ExpenseRequest, ExpenseRequestBuilder> {
  _$ExpenseRequest? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  ExpenseRequestAmountTypeEnum? _amountType;
  ExpenseRequestAmountTypeEnum? get amountType => _$this._amountType;
  set amountType(ExpenseRequestAmountTypeEnum? amountType) =>
      _$this._amountType = amountType;

  String? _cardId;
  String? get cardId => _$this._cardId;
  set cardId(String? cardId) => _$this._cardId = cardId;

  String? _categoryId;
  String? get categoryId => _$this._categoryId;
  set categoryId(String? categoryId) => _$this._categoryId = categoryId;

  Date? _date;
  Date? get date => _$this._date;
  set date(Date? date) => _$this._date = date;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  int? _firstInstallmentNumber;
  int? get firstInstallmentNumber => _$this._firstInstallmentNumber;
  set firstInstallmentNumber(int? firstInstallmentNumber) =>
      _$this._firstInstallmentNumber = firstInstallmentNumber;

  int? _installmentCount;
  int? get installmentCount => _$this._installmentCount;
  set installmentCount(int? installmentCount) =>
      _$this._installmentCount = installmentCount;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  bool? _paid;
  bool? get paid => _$this._paid;
  set paid(bool? paid) => _$this._paid = paid;

  String? _paidBy;
  String? get paidBy => _$this._paidBy;
  set paidBy(String? paidBy) => _$this._paidBy = paidBy;

  ExpenseRequestPaymentMethodEnum? _paymentMethod;
  ExpenseRequestPaymentMethodEnum? get paymentMethod => _$this._paymentMethod;
  set paymentMethod(ExpenseRequestPaymentMethodEnum? paymentMethod) =>
      _$this._paymentMethod = paymentMethod;

  bool? _recurring;
  bool? get recurring => _$this._recurring;
  set recurring(bool? recurring) => _$this._recurring = recurring;

  ExpenseRequestRecurringScopeEnum? _recurringScope;
  ExpenseRequestRecurringScopeEnum? get recurringScope =>
      _$this._recurringScope;
  set recurringScope(ExpenseRequestRecurringScopeEnum? recurringScope) =>
      _$this._recurringScope = recurringScope;

  String? _recurringUntil;
  String? get recurringUntil => _$this._recurringUntil;
  set recurringUntil(String? recurringUntil) =>
      _$this._recurringUntil = recurringUntil;

  ExpenseRequestBuilder() {
    ExpenseRequest._defaults(this);
  }

  ExpenseRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _amountType = $v.amountType;
      _cardId = $v.cardId;
      _categoryId = $v.categoryId;
      _date = $v.date;
      _description = $v.description;
      _firstInstallmentNumber = $v.firstInstallmentNumber;
      _installmentCount = $v.installmentCount;
      _note = $v.note;
      _paid = $v.paid;
      _paidBy = $v.paidBy;
      _paymentMethod = $v.paymentMethod;
      _recurring = $v.recurring;
      _recurringScope = $v.recurringScope;
      _recurringUntil = $v.recurringUntil;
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
          amountType: amountType,
          cardId: cardId,
          categoryId: BuiltValueNullFieldError.checkNotNull(
              categoryId, r'ExpenseRequest', 'categoryId'),
          date: BuiltValueNullFieldError.checkNotNull(
              date, r'ExpenseRequest', 'date'),
          description: BuiltValueNullFieldError.checkNotNull(
              description, r'ExpenseRequest', 'description'),
          firstInstallmentNumber: firstInstallmentNumber,
          installmentCount: BuiltValueNullFieldError.checkNotNull(
              installmentCount, r'ExpenseRequest', 'installmentCount'),
          note: note,
          paid: paid,
          paidBy: paidBy,
          paymentMethod: BuiltValueNullFieldError.checkNotNull(
              paymentMethod, r'ExpenseRequest', 'paymentMethod'),
          recurring: recurring,
          recurringScope: recurringScope,
          recurringUntil: recurringUntil,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
