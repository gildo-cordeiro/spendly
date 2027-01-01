//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/card_invoice_purchase.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'card_invoice_detail.g.dart';

/// CardInvoiceDetail
///
/// Properties:
/// * [amountCents] - Soma das parcelas da fatura, em centavos
/// * [cardId] 
/// * [closingDate] - Dia em que a fatura fecha; compras a partir dele entram na fatura seguinte
/// * [dueDate] 
/// * [month] - Mês de vencimento da fatura (AAAA-MM)
/// * [purchases] - Compras da fatura, da lançada por último para a lançada primeiro
/// * [status] - OPEN antes do fechamento, CLOSED depois dele, PAID quando todas as parcelas estão pagas
@BuiltValue()
abstract class CardInvoiceDetail implements Built<CardInvoiceDetail, CardInvoiceDetailBuilder> {
  /// Soma das parcelas da fatura, em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  @BuiltValueField(wireName: r'cardId')
  String get cardId;

  /// Dia em que a fatura fecha; compras a partir dele entram na fatura seguinte
  @BuiltValueField(wireName: r'closingDate')
  Date get closingDate;

  @BuiltValueField(wireName: r'dueDate')
  Date get dueDate;

  /// Mês de vencimento da fatura (AAAA-MM)
  @BuiltValueField(wireName: r'month')
  String get month;

  /// Compras da fatura, da lançada por último para a lançada primeiro
  @BuiltValueField(wireName: r'purchases')
  BuiltList<CardInvoicePurchase> get purchases;

  /// OPEN antes do fechamento, CLOSED depois dele, PAID quando todas as parcelas estão pagas
  @BuiltValueField(wireName: r'status')
  CardInvoiceDetailStatusEnum get status;
  // enum statusEnum {  OPEN,  CLOSED,  PAID,  };

  CardInvoiceDetail._();

  factory CardInvoiceDetail([void updates(CardInvoiceDetailBuilder b)]) = _$CardInvoiceDetail;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CardInvoiceDetailBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CardInvoiceDetail> get serializer => _$CardInvoiceDetailSerializer();
}

class _$CardInvoiceDetailSerializer implements PrimitiveSerializer<CardInvoiceDetail> {
  @override
  final Iterable<Type> types = const [CardInvoiceDetail, _$CardInvoiceDetail];

  @override
  final String wireName = r'CardInvoiceDetail';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CardInvoiceDetail object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
    yield r'cardId';
    yield serializers.serialize(
      object.cardId,
      specifiedType: const FullType(String),
    );
    yield r'closingDate';
    yield serializers.serialize(
      object.closingDate,
      specifiedType: const FullType(Date),
    );
    yield r'dueDate';
    yield serializers.serialize(
      object.dueDate,
      specifiedType: const FullType(Date),
    );
    yield r'month';
    yield serializers.serialize(
      object.month,
      specifiedType: const FullType(String),
    );
    yield r'purchases';
    yield serializers.serialize(
      object.purchases,
      specifiedType: const FullType(BuiltList, [FullType(CardInvoicePurchase)]),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(CardInvoiceDetailStatusEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CardInvoiceDetail object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CardInvoiceDetailBuilder result,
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
        case r'cardId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.cardId = valueDes;
          break;
        case r'closingDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.closingDate = valueDes;
          break;
        case r'dueDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.dueDate = valueDes;
          break;
        case r'month':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.month = valueDes;
          break;
        case r'purchases':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CardInvoicePurchase)]),
          ) as BuiltList<CardInvoicePurchase>;
          result.purchases.replace(valueDes);
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CardInvoiceDetailStatusEnum),
          ) as CardInvoiceDetailStatusEnum;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CardInvoiceDetail deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CardInvoiceDetailBuilder();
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


/// OPEN antes do fechamento, CLOSED depois dele, PAID quando todas as parcelas estão pagas
class CardInvoiceDetailStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'OPEN')
  static const CardInvoiceDetailStatusEnum OPEN = _$cardInvoiceDetailStatusEnum_OPEN;
  @BuiltValueEnumConst(wireName: r'CLOSED')
  static const CardInvoiceDetailStatusEnum CLOSED = _$cardInvoiceDetailStatusEnum_CLOSED;
  @BuiltValueEnumConst(wireName: r'PAID')
  static const CardInvoiceDetailStatusEnum PAID = _$cardInvoiceDetailStatusEnum_PAID;

  static Serializer<CardInvoiceDetailStatusEnum> get serializer => _$cardInvoiceDetailStatusEnumSerializer;

  const CardInvoiceDetailStatusEnum._(String name): super(name);

  static BuiltSet<CardInvoiceDetailStatusEnum> get values => _$cardInvoiceDetailStatusEnumValues;
  static CardInvoiceDetailStatusEnum valueOf(String name) => _$cardInvoiceDetailStatusEnumValueOf(name);
}

