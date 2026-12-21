//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'card_request.g.dart';

/// CardRequest
///
/// Properties:
/// * [brand] - Bandeira do cartão
/// * [closingDay] - Dia do mês em que a fatura fecha. Compras a partir desse dia entram na fatura seguinte; em meses mais curtos vale o último dia.
/// * [color] 
/// * [dueDay] - Dia do mês em que a fatura vence. Se for maior que o dia de fechamento, vence no mês do fechamento; senão, no mês seguinte.
/// * [lastDigits] - Últimos 4 dígitos do cartão; nunca envie o número completo
/// * [name] 
@BuiltValue()
abstract class CardRequest implements Built<CardRequest, CardRequestBuilder> {
  /// Bandeira do cartão
  @BuiltValueField(wireName: r'brand')
  CardRequestBrandEnum get brand;
  // enum brandEnum {  VISA,  MASTERCARD,  ELO,  AMEX,  HIPERCARD,  OTHER,  };

  /// Dia do mês em que a fatura fecha. Compras a partir desse dia entram na fatura seguinte; em meses mais curtos vale o último dia.
  @BuiltValueField(wireName: r'closingDay')
  int get closingDay;

  @BuiltValueField(wireName: r'color')
  String get color;

  /// Dia do mês em que a fatura vence. Se for maior que o dia de fechamento, vence no mês do fechamento; senão, no mês seguinte.
  @BuiltValueField(wireName: r'dueDay')
  int get dueDay;

  /// Últimos 4 dígitos do cartão; nunca envie o número completo
  @BuiltValueField(wireName: r'lastDigits')
  String? get lastDigits;

  @BuiltValueField(wireName: r'name')
  String get name;

  CardRequest._();

  factory CardRequest([void updates(CardRequestBuilder b)]) = _$CardRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CardRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CardRequest> get serializer => _$CardRequestSerializer();
}

class _$CardRequestSerializer implements PrimitiveSerializer<CardRequest> {
  @override
  final Iterable<Type> types = const [CardRequest, _$CardRequest];

  @override
  final String wireName = r'CardRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CardRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'brand';
    yield serializers.serialize(
      object.brand,
      specifiedType: const FullType(CardRequestBrandEnum),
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
    CardRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CardRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'brand':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CardRequestBrandEnum),
          ) as CardRequestBrandEnum;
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
  CardRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CardRequestBuilder();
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
class CardRequestBrandEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'VISA')
  static const CardRequestBrandEnum VISA = _$cardRequestBrandEnum_VISA;
  @BuiltValueEnumConst(wireName: r'MASTERCARD')
  static const CardRequestBrandEnum MASTERCARD = _$cardRequestBrandEnum_MASTERCARD;
  @BuiltValueEnumConst(wireName: r'ELO')
  static const CardRequestBrandEnum ELO = _$cardRequestBrandEnum_ELO;
  @BuiltValueEnumConst(wireName: r'AMEX')
  static const CardRequestBrandEnum AMEX = _$cardRequestBrandEnum_AMEX;
  @BuiltValueEnumConst(wireName: r'HIPERCARD')
  static const CardRequestBrandEnum HIPERCARD = _$cardRequestBrandEnum_HIPERCARD;
  @BuiltValueEnumConst(wireName: r'OTHER')
  static const CardRequestBrandEnum OTHER = _$cardRequestBrandEnum_OTHER;

  static Serializer<CardRequestBrandEnum> get serializer => _$cardRequestBrandEnumSerializer;

  const CardRequestBrandEnum._(String name): super(name);

  static BuiltSet<CardRequestBrandEnum> get values => _$cardRequestBrandEnumValues;
  static CardRequestBrandEnum valueOf(String name) => _$cardRequestBrandEnumValueOf(name);
}

