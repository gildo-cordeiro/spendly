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

Serializer<ExpensePaymentMethodEnum> _$expensePaymentMethodEnumSerializer =
    _$ExpensePaymentMethodEnumSerializer();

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

class _$Expense extends Expense {
  @override
  final int amountCents;
  @override
  final Card? card;
  @override
  final Category category;
  @override
  final DateTime createdAt;
  @override
  final Date date;
  @override
  final String description;
  @override
  final int firstInstallmentNumber;
  @override
  final String id;
  @override
  final int installmentCount;
  @override
  final BuiltList<Installment> installments;
  @override
  final String? note;
  @override
  final ExpenseAuthor paidBy;
  @override
  final ExpensePaymentMethodEnum paymentMethod;
  @override
  final bool recurring;
  @override
  final String? recurringUntil;
  @override
  final ExpenseAuthor registeredBy;

  factory _$Expense([void Function(ExpenseBuilder)? updates]) =>
      (ExpenseBuilder()..update(updates))._build();

  _$Expense._(
      {required this.amountCents,
      this.card,
      required this.category,
      required this.createdAt,
      required this.date,
      required this.description,
      required this.firstInstallmentNumber,
      required this.id,
      required this.installmentCount,
      required this.installments,
      this.note,
      required this.paidBy,
      required this.paymentMethod,
      required this.recurring,
      this.recurringUntil,
      required this.registeredBy})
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
        card == other.card &&
        category == other.category &&
        createdAt == other.createdAt &&
        date == other.date &&
        description == other.description &&
        firstInstallmentNumber == other.firstInstallmentNumber &&
        id == other.id &&
        installmentCount == other.installmentCount &&
        installments == other.installments &&
        note == other.note &&
        paidBy == other.paidBy &&
        paymentMethod == other.paymentMethod &&
        recurring == other.recurring &&
        recurringUntil == other.recurringUntil &&
        registeredBy == other.registeredBy;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountCents.hashCode);
    _$hash = $jc(_$hash, card.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, date.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, firstInstallmentNumber.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, installmentCount.hashCode);
    _$hash = $jc(_$hash, installments.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, paidBy.hashCode);
    _$hash = $jc(_$hash, paymentMethod.hashCode);
    _$hash = $jc(_$hash, recurring.hashCode);
    _$hash = $jc(_$hash, recurringUntil.hashCode);
    _$hash = $jc(_$hash, registeredBy.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Expense')
          ..add('amountCents', amountCents)
          ..add('card', card)
          ..add('category', category)
          ..add('createdAt', createdAt)
          ..add('date', date)
          ..add('description', description)
          ..add('firstInstallmentNumber', firstInstallmentNumber)
          ..add('id', id)
          ..add('installmentCount', installmentCount)
          ..add('installments', installments)
          ..add('note', note)
          ..add('paidBy', paidBy)
          ..add('paymentMethod', paymentMethod)
          ..add('recurring', recurring)
          ..add('recurringUntil', recurringUntil)
          ..add('registeredBy', registeredBy))
        .toString();
  }
}

class ExpenseBuilder implements Builder<Expense, ExpenseBuilder> {
  _$Expense? _$v;

  int? _amountCents;
  int? get amountCents => _$this._amountCents;
  set amountCents(int? amountCents) => _$this._amountCents = amountCents;

  CardBuilder? _card;
  CardBuilder get card => _$this._card ??= CardBuilder();
  set card(CardBuilder? card) => _$this._card = card;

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

  int? _firstInstallmentNumber;
  int? get firstInstallmentNumber => _$this._firstInstallmentNumber;
  set firstInstallmentNumber(int? firstInstallmentNumber) =>
      _$this._firstInstallmentNumber = firstInstallmentNumber;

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

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  ExpenseAuthorBuilder? _paidBy;
  ExpenseAuthorBuilder get paidBy => _$this._paidBy ??= ExpenseAuthorBuilder();
  set paidBy(ExpenseAuthorBuilder? paidBy) => _$this._paidBy = paidBy;

  ExpensePaymentMethodEnum? _paymentMethod;
  ExpensePaymentMethodEnum? get paymentMethod => _$this._paymentMethod;
  set paymentMethod(ExpensePaymentMethodEnum? paymentMethod) =>
      _$this._paymentMethod = paymentMethod;

  bool? _recurring;
  bool? get recurring => _$this._recurring;
  set recurring(bool? recurring) => _$this._recurring = recurring;

  String? _recurringUntil;
  String? get recurringUntil => _$this._recurringUntil;
  set recurringUntil(String? recurringUntil) =>
      _$this._recurringUntil = recurringUntil;

  ExpenseAuthorBuilder? _registeredBy;
  ExpenseAuthorBuilder get registeredBy =>
      _$this._registeredBy ??= ExpenseAuthorBuilder();
  set registeredBy(ExpenseAuthorBuilder? registeredBy) =>
      _$this._registeredBy = registeredBy;

  ExpenseBuilder() {
    Expense._defaults(this);
  }

  ExpenseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountCents = $v.amountCents;
      _card = $v.card?.toBuilder();
      _category = $v.category.toBuilder();
      _createdAt = $v.createdAt;
      _date = $v.date;
      _description = $v.description;
      _firstInstallmentNumber = $v.firstInstallmentNumber;
      _id = $v.id;
      _installmentCount = $v.installmentCount;
      _installments = $v.installments.toBuilder();
      _note = $v.note;
      _paidBy = $v.paidBy.toBuilder();
      _paymentMethod = $v.paymentMethod;
      _recurring = $v.recurring;
      _recurringUntil = $v.recurringUntil;
      _registeredBy = $v.registeredBy.toBuilder();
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
            card: _card?.build(),
            category: category.build(),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'Expense', 'createdAt'),
            date:
                BuiltValueNullFieldError.checkNotNull(date, r'Expense', 'date'),
            description: BuiltValueNullFieldError.checkNotNull(
                description, r'Expense', 'description'),
            firstInstallmentNumber: BuiltValueNullFieldError.checkNotNull(
                firstInstallmentNumber, r'Expense', 'firstInstallmentNumber'),
            id: BuiltValueNullFieldError.checkNotNull(id, r'Expense', 'id'),
            installmentCount: BuiltValueNullFieldError.checkNotNull(
                installmentCount, r'Expense', 'installmentCount'),
            installments: installments.build(),
            note: note,
            paidBy: paidBy.build(),
            paymentMethod: BuiltValueNullFieldError.checkNotNull(
                paymentMethod, r'Expense', 'paymentMethod'),
            recurring: BuiltValueNullFieldError.checkNotNull(
                recurring, r'Expense', 'recurring'),
            recurringUntil: recurringUntil,
            registeredBy: registeredBy.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'card';
        _card?.build();
        _$failedField = 'category';
        category.build();

        _$failedField = 'installments';
        installments.build();

        _$failedField = 'paidBy';
        paidBy.build();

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
