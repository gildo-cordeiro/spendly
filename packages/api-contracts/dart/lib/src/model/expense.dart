//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/installment.dart';
import 'package:spendly_api/src/model/card.dart';
import 'package:spendly_api/src/model/date.dart';
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/category.dart';
import 'package:spendly_api/src/model/expense_author.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'expense.g.dart';

/// Expense
///
/// Properties:
/// * [amountCents] - Valor total da compra em centavos
/// * [card] - Cartão da compra, quando informado
/// * [category] 
/// * [createdAt] 
/// * [date] 
/// * [description] 
/// * [firstInstallmentNumber] - Número da primeira parcela lançada; maior que 1 quando a compra entrou já em andamento
/// * [id] 
/// * [installmentCount] 
/// * [installments] - Parcelas em ordem; compra à vista tem uma só
/// * [note] - Observação livre; ausente quando não há
/// * [paidBy] - Quem pagou a despesa; é quem registrou, salvo no Casal quando outro integrante pagou
/// * [paymentMethod] - Forma de pagamento: crédito, débito, PIX, dinheiro ou outros
/// * [recurring] - Despesa fixa, que se repete todo mês
/// * [recurringUntil] - Mês (AAAA-MM) da última cobrança da despesa fixa; ausente quando não tem fim
/// * [registeredBy] 
@BuiltValue()
abstract class Expense implements Built<Expense, ExpenseBuilder> {
  /// Valor total da compra em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  /// Cartão da compra, quando informado
  @BuiltValueField(wireName: r'card')
  Card? get card;

  @BuiltValueField(wireName: r'category')
  Category get category;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'description')
  String get description;

  /// Número da primeira parcela lançada; maior que 1 quando a compra entrou já em andamento
  @BuiltValueField(wireName: r'firstInstallmentNumber')
  int get firstInstallmentNumber;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'installmentCount')
  int get installmentCount;

  /// Parcelas em ordem; compra à vista tem uma só
  @BuiltValueField(wireName: r'installments')
  BuiltList<Installment> get installments;

  /// Observação livre; ausente quando não há
  @BuiltValueField(wireName: r'note')
  String? get note;

  /// Quem pagou a despesa; é quem registrou, salvo no Casal quando outro integrante pagou
  @BuiltValueField(wireName: r'paidBy')
  ExpenseAuthor get paidBy;

  /// Forma de pagamento: crédito, débito, PIX, dinheiro ou outros
  @BuiltValueField(wireName: r'paymentMethod')
  ExpensePaymentMethodEnum get paymentMethod;
  // enum paymentMethodEnum {  CREDIT,  DEBIT,  PIX,  CASH,  OTHER,  };

  /// Despesa fixa, que se repete todo mês
  @BuiltValueField(wireName: r'recurring')
  bool get recurring;

  /// Mês (AAAA-MM) da última cobrança da despesa fixa; ausente quando não tem fim
  @BuiltValueField(wireName: r'recurringUntil')
  String? get recurringUntil;

  @BuiltValueField(wireName: r'registeredBy')
  ExpenseAuthor get registeredBy;

  Expense._();

  factory Expense([void updates(ExpenseBuilder b)]) = _$Expense;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ExpenseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Expense> get serializer => _$ExpenseSerializer();
}

class _$ExpenseSerializer implements PrimitiveSerializer<Expense> {
  @override
  final Iterable<Type> types = const [Expense, _$Expense];

  @override
  final String wireName = r'Expense';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Expense object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
    if (object.card != null) {
      yield r'card';
      yield serializers.serialize(
        object.card,
        specifiedType: const FullType(Card),
      );
    }
    yield r'category';
    yield serializers.serialize(
      object.category,
      specifiedType: const FullType(Category),
    );
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(Date),
    );
    yield r'description';
    yield serializers.serialize(
      object.description,
      specifiedType: const FullType(String),
    );
    yield r'firstInstallmentNumber';
    yield serializers.serialize(
      object.firstInstallmentNumber,
      specifiedType: const FullType(int),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'installmentCount';
    yield serializers.serialize(
      object.installmentCount,
      specifiedType: const FullType(int),
    );
    yield r'installments';
    yield serializers.serialize(
      object.installments,
      specifiedType: const FullType(BuiltList, [FullType(Installment)]),
    );
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType(String),
      );
    }
    yield r'paidBy';
    yield serializers.serialize(
      object.paidBy,
      specifiedType: const FullType(ExpenseAuthor),
    );
    yield r'paymentMethod';
    yield serializers.serialize(
      object.paymentMethod,
      specifiedType: const FullType(ExpensePaymentMethodEnum),
    );
    yield r'recurring';
    yield serializers.serialize(
      object.recurring,
      specifiedType: const FullType(bool),
    );
    if (object.recurringUntil != null) {
      yield r'recurringUntil';
      yield serializers.serialize(
        object.recurringUntil,
        specifiedType: const FullType(String),
      );
    }
    yield r'registeredBy';
    yield serializers.serialize(
      object.registeredBy,
      specifiedType: const FullType(ExpenseAuthor),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Expense object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ExpenseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'amountCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountCents = valueDes;
          break;
        case r'card':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Card),
          ) as Card?;
          if (valueDes == null) continue;
          result.card.replace(valueDes);
          break;
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Category),
          ) as Category;
          result.category.replace(valueDes);
          break;
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.date = valueDes;
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.description = valueDes;
          break;
        case r'firstInstallmentNumber':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.firstInstallmentNumber = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'installmentCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.installmentCount = valueDes;
          break;
        case r'installments':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Installment)]),
          ) as BuiltList<Installment>;
          result.installments.replace(valueDes);
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'paidBy':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ExpenseAuthor),
          ) as ExpenseAuthor;
          result.paidBy.replace(valueDes);
          break;
        case r'paymentMethod':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ExpensePaymentMethodEnum),
          ) as ExpensePaymentMethodEnum;
          result.paymentMethod = valueDes;
          break;
        case r'recurring':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.recurring = valueDes;
          break;
        case r'recurringUntil':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.recurringUntil = valueDes;
          break;
        case r'registeredBy':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ExpenseAuthor),
          ) as ExpenseAuthor;
          result.registeredBy.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Expense deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ExpenseBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


/// Forma de pagamento: crédito, débito, PIX, dinheiro ou outros
class ExpensePaymentMethodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'CREDIT')
  static const ExpensePaymentMethodEnum CREDIT = _$expensePaymentMethodEnum_CREDIT;
  @BuiltValueEnumConst(wireName: r'DEBIT')
  static const ExpensePaymentMethodEnum DEBIT = _$expensePaymentMethodEnum_DEBIT;
  @BuiltValueEnumConst(wireName: r'PIX')
  static const ExpensePaymentMethodEnum PIX = _$expensePaymentMethodEnum_PIX;
  @BuiltValueEnumConst(wireName: r'CASH')
  static const ExpensePaymentMethodEnum CASH = _$expensePaymentMethodEnum_CASH;
  @BuiltValueEnumConst(wireName: r'OTHER')
  static const ExpensePaymentMethodEnum OTHER = _$expensePaymentMethodEnum_OTHER;

  static Serializer<ExpensePaymentMethodEnum> get serializer => _$expensePaymentMethodEnumSerializer;

  const ExpensePaymentMethodEnum._(String name): super(name);

  static BuiltSet<ExpensePaymentMethodEnum> get values => _$expensePaymentMethodEnumValues;
  static ExpensePaymentMethodEnum valueOf(String name) => _$expensePaymentMethodEnumValueOf(name);
}

