//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'card_invoice_summary.g.dart';

/// CardInvoiceSummary
///
/// Properties:
/// * [amountCents] - Soma das parcelas da fatura, em centavos
/// * [cardId] 
/// * [dueDate] 
/// * [month] - Mês de vencimento da fatura (AAAA-MM)
/// * [paid] - Verdadeiro quando todas as parcelas da fatura estão pagas
@BuiltValue()
abstract class CardInvoiceSummary implements Built<CardInvoiceSummary, CardInvoiceSummaryBuilder> {
  /// Soma das parcelas da fatura, em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  @BuiltValueField(wireName: r'cardId')
  String get cardId;

  @BuiltValueField(wireName: r'dueDate')
  Date get dueDate;

  /// Mês de vencimento da fatura (AAAA-MM)
  @BuiltValueField(wireName: r'month')
  String get month;

  /// Verdadeiro quando todas as parcelas da fatura estão pagas
  @BuiltValueField(wireName: r'paid')
  bool get paid;

  CardInvoiceSummary._();

  factory CardInvoiceSummary([void updates(CardInvoiceSummaryBuilder b)]) = _$CardInvoiceSummary;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CardInvoiceSummaryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CardInvoiceSummary> get serializer => _$CardInvoiceSummarySerializer();
}

class _$CardInvoiceSummarySerializer implements PrimitiveSerializer<CardInvoiceSummary> {
  @override
  final Iterable<Type> types = const [CardInvoiceSummary, _$CardInvoiceSummary];

  @override
  final String wireName = r'CardInvoiceSummary';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CardInvoiceSummary object, {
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
    yield r'paid';
    yield serializers.serialize(
      object.paid,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CardInvoiceSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CardInvoiceSummaryBuilder result,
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
        case r'paid':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.paid = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CardInvoiceSummary deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CardInvoiceSummaryBuilder();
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


