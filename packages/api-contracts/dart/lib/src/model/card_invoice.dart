//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'card_invoice.g.dart';

/// CardInvoice
///
/// Properties:
/// * [cardId] 
/// * [installmentCount] - Quantidade de parcelas da fatura que mudaram de situação
/// * [month] - Mês de vencimento da fatura (AAAA-MM)
@BuiltValue()
abstract class CardInvoice implements Built<CardInvoice, CardInvoiceBuilder> {
  @BuiltValueField(wireName: r'cardId')
  String get cardId;

  /// Quantidade de parcelas da fatura que mudaram de situação
  @BuiltValueField(wireName: r'installmentCount')
  int get installmentCount;

  /// Mês de vencimento da fatura (AAAA-MM)
  @BuiltValueField(wireName: r'month')
  String get month;

  CardInvoice._();

  factory CardInvoice([void updates(CardInvoiceBuilder b)]) = _$CardInvoice;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CardInvoiceBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CardInvoice> get serializer => _$CardInvoiceSerializer();
}

class _$CardInvoiceSerializer implements PrimitiveSerializer<CardInvoice> {
  @override
  final Iterable<Type> types = const [CardInvoice, _$CardInvoice];

  @override
  final String wireName = r'CardInvoice';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CardInvoice object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'cardId';
    yield serializers.serialize(
      object.cardId,
      specifiedType: const FullType(String),
    );
    yield r'installmentCount';
    yield serializers.serialize(
      object.installmentCount,
      specifiedType: const FullType(int),
    );
    yield r'month';
    yield serializers.serialize(
      object.month,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CardInvoice object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CardInvoiceBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'cardId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.cardId = valueDes;
          break;
        case r'installmentCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.installmentCount = valueDes;
          break;
        case r'month':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.month = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CardInvoice deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CardInvoiceBuilder();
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


