//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'card_invoice_purchase.g.dart';

/// CardInvoicePurchase
///
/// Properties:
/// * [amountCents] - Valor da parcela nesta fatura, em centavos
/// * [date] - Data da compra
/// * [description] 
/// * [expenseId] 
/// * [installmentCount] 
/// * [installmentNumber] - Número da parcela que cai nesta fatura
/// * [paid] 
/// * [registeredAt] - Momento em que a compra foi lançada no Spendly
@BuiltValue()
abstract class CardInvoicePurchase implements Built<CardInvoicePurchase, CardInvoicePurchaseBuilder> {
  /// Valor da parcela nesta fatura, em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  /// Data da compra
  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'description')
  String get description;

  @BuiltValueField(wireName: r'expenseId')
  String get expenseId;

  @BuiltValueField(wireName: r'installmentCount')
  int get installmentCount;

  /// Número da parcela que cai nesta fatura
  @BuiltValueField(wireName: r'installmentNumber')
  int get installmentNumber;

  @BuiltValueField(wireName: r'paid')
  bool get paid;

  /// Momento em que a compra foi lançada no Spendly
  @BuiltValueField(wireName: r'registeredAt')
  DateTime get registeredAt;

  CardInvoicePurchase._();

  factory CardInvoicePurchase([void updates(CardInvoicePurchaseBuilder b)]) = _$CardInvoicePurchase;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CardInvoicePurchaseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CardInvoicePurchase> get serializer => _$CardInvoicePurchaseSerializer();
}

class _$CardInvoicePurchaseSerializer implements PrimitiveSerializer<CardInvoicePurchase> {
  @override
  final Iterable<Type> types = const [CardInvoicePurchase, _$CardInvoicePurchase];

  @override
  final String wireName = r'CardInvoicePurchase';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CardInvoicePurchase object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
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
    yield r'expenseId';
    yield serializers.serialize(
      object.expenseId,
      specifiedType: const FullType(String),
    );
    yield r'installmentCount';
    yield serializers.serialize(
      object.installmentCount,
      specifiedType: const FullType(int),
    );
    yield r'installmentNumber';
    yield serializers.serialize(
      object.installmentNumber,
      specifiedType: const FullType(int),
    );
    yield r'paid';
    yield serializers.serialize(
      object.paid,
      specifiedType: const FullType(bool),
    );
    yield r'registeredAt';
    yield serializers.serialize(
      object.registeredAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CardInvoicePurchase object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CardInvoicePurchaseBuilder result,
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
        case r'expenseId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.expenseId = valueDes;
          break;
        case r'installmentCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.installmentCount = valueDes;
          break;
        case r'installmentNumber':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.installmentNumber = valueDes;
          break;
        case r'paid':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.paid = valueDes;
          break;
        case r'registeredAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.registeredAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CardInvoicePurchase deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CardInvoicePurchaseBuilder();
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


