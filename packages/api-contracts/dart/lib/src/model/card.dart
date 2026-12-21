//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'card.g.dart';

/// Card
///
/// Properties:
/// * [archived] 
/// * [brand] - Bandeira do cartão
/// * [closingDay] - Dia do mês em que a fatura fecha. Compras a partir desse dia entram na fatura seguinte; em meses mais curtos vale o último dia.
/// * [color] 
/// * [dueDay] - Dia do mês em que a fatura vence. Se for maior que o dia de fechamento, vence no mês do fechamento; senão, no mês seguinte.
/// * [id] 
/// * [lastDigits] 
/// * [name] 
@BuiltValue()
abstract class Card implements Built<Card, CardBuilder> {
  @BuiltValueField(wireName: r'archived')
  bool get archived;

  /// Bandeira do cartão
  @BuiltValueField(wireName: r'brand')
  CardBrandEnum get brand;
  // enum brandEnum {  VISA,  MASTERCARD,  ELO,  AMEX,  HIPERCARD,  OTHER,  };

  /// Dia do mês em que a fatura fecha. Compras a partir desse dia entram na fatura seguinte; em meses mais curtos vale o último dia.
  @BuiltValueField(wireName: r'closingDay')
  int get closingDay;

  @BuiltValueField(wireName: r'color')
  String get color;

  /// Dia do mês em que a fatura vence. Se for maior que o dia de fechamento, vence no mês do fechamento; senão, no mês seguinte.
  @BuiltValueField(wireName: r'dueDay')
  int get dueDay;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'lastDigits')
  String? get lastDigits;

  @BuiltValueField(wireName: r'name')
  String get name;

  Card._();

  factory Card([void updates(CardBuilder b)]) = _$Card;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CardBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Card> get serializer => _$CardSerializer();
}

class _$CardSerializer implements PrimitiveSerializer<Card> {
  @override
  final Iterable<Type> types = const [Card, _$Card];

  @override
  final String wireName = r'Card';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Card object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'archived';
    yield serializers.serialize(
      object.archived,
      specifiedType: const FullType(bool),
    );
    yield r'brand';
    yield serializers.serialize(
      object.brand,
      specifiedType: const FullType(CardBrandEnum),
    );
    yield r'closingDay';
    yield serializers.serialize(
      object.closingDay,
      specifiedType: const FullType(int),
    );
    yield r'color';
    yield serializers.serialize(
      object.color,
      specifiedType: const FullType(String),
    );
    yield r'dueDay';
    yield serializers.serialize(
      object.dueDay,
      specifiedType: const FullType(int),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    if (object.lastDigits != null) {
      yield r'lastDigits';
      yield serializers.serialize(
        object.lastDigits,
        specifiedType: const FullType(String),
      );
    }
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Card object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CardBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'archived':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.archived = valueDes;
          break;
        case r'brand':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CardBrandEnum),
          ) as CardBrandEnum;
          result.brand = valueDes;
          break;
        case r'closingDay':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.closingDay = valueDes;
          break;
        case r'color':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.color = valueDes;
          break;
        case r'dueDay':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.dueDay = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'lastDigits':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.lastDigits = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Card deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CardBuilder();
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


/// Bandeira do cartão
class CardBrandEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'VISA')
  static const CardBrandEnum VISA = _$cardBrandEnum_VISA;
  @BuiltValueEnumConst(wireName: r'MASTERCARD')
  static const CardBrandEnum MASTERCARD = _$cardBrandEnum_MASTERCARD;
  @BuiltValueEnumConst(wireName: r'ELO')
  static const CardBrandEnum ELO = _$cardBrandEnum_ELO;
  @BuiltValueEnumConst(wireName: r'AMEX')
  static const CardBrandEnum AMEX = _$cardBrandEnum_AMEX;
  @BuiltValueEnumConst(wireName: r'HIPERCARD')
  static const CardBrandEnum HIPERCARD = _$cardBrandEnum_HIPERCARD;
  @BuiltValueEnumConst(wireName: r'OTHER')
  static const CardBrandEnum OTHER = _$cardBrandEnum_OTHER;

  static Serializer<CardBrandEnum> get serializer => _$cardBrandEnumSerializer;

  const CardBrandEnum._(String name): super(name);

  static BuiltSet<CardBrandEnum> get values => _$cardBrandEnumValues;
  static CardBrandEnum valueOf(String name) => _$cardBrandEnumValueOf(name);
}

