//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'payment_method_share.g.dart';

/// PaymentMethodShare
///
/// Properties:
/// * [paymentMethod] - Forma de pagamento: crédito, débito, PIX, dinheiro ou outros
/// * [shareBasisPoints] - Participação no total do mês em pontos-base (10000 = 100%); a lista soma 10000
/// * [totalCents] 
@BuiltValue()
abstract class PaymentMethodShare implements Built<PaymentMethodShare, PaymentMethodShareBuilder> {
  /// Forma de pagamento: crédito, débito, PIX, dinheiro ou outros
  @BuiltValueField(wireName: r'paymentMethod')
  PaymentMethodSharePaymentMethodEnum get paymentMethod;
  // enum paymentMethodEnum {  CREDIT,  DEBIT,  PIX,  CASH,  OTHER,  };

  /// Participação no total do mês em pontos-base (10000 = 100%); a lista soma 10000
  @BuiltValueField(wireName: r'shareBasisPoints')
  int get shareBasisPoints;

  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  PaymentMethodShare._();

  factory PaymentMethodShare([void updates(PaymentMethodShareBuilder b)]) = _$PaymentMethodShare;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PaymentMethodShareBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PaymentMethodShare> get serializer => _$PaymentMethodShareSerializer();
}

class _$PaymentMethodShareSerializer implements PrimitiveSerializer<PaymentMethodShare> {
  @override
  final Iterable<Type> types = const [PaymentMethodShare, _$PaymentMethodShare];

  @override
  final String wireName = r'PaymentMethodShare';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PaymentMethodShare object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'paymentMethod';
    yield serializers.serialize(
      object.paymentMethod,
      specifiedType: const FullType(PaymentMethodSharePaymentMethodEnum),
    );
    yield r'shareBasisPoints';
    yield serializers.serialize(
      object.shareBasisPoints,
      specifiedType: const FullType(int),
    );
    yield r'totalCents';
    yield serializers.serialize(
      object.totalCents,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PaymentMethodShare object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PaymentMethodShareBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'paymentMethod':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PaymentMethodSharePaymentMethodEnum),
          ) as PaymentMethodSharePaymentMethodEnum;
          result.paymentMethod = valueDes;
          break;
        case r'shareBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.shareBasisPoints = valueDes;
          break;
        case r'totalCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.totalCents = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PaymentMethodShare deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PaymentMethodShareBuilder();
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
class PaymentMethodSharePaymentMethodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'CREDIT')
  static const PaymentMethodSharePaymentMethodEnum CREDIT = _$paymentMethodSharePaymentMethodEnum_CREDIT;
  @BuiltValueEnumConst(wireName: r'DEBIT')
  static const PaymentMethodSharePaymentMethodEnum DEBIT = _$paymentMethodSharePaymentMethodEnum_DEBIT;
  @BuiltValueEnumConst(wireName: r'PIX')
  static const PaymentMethodSharePaymentMethodEnum PIX = _$paymentMethodSharePaymentMethodEnum_PIX;
  @BuiltValueEnumConst(wireName: r'CASH')
  static const PaymentMethodSharePaymentMethodEnum CASH = _$paymentMethodSharePaymentMethodEnum_CASH;
  @BuiltValueEnumConst(wireName: r'OTHER')
  static const PaymentMethodSharePaymentMethodEnum OTHER = _$paymentMethodSharePaymentMethodEnum_OTHER;

  static Serializer<PaymentMethodSharePaymentMethodEnum> get serializer => _$paymentMethodSharePaymentMethodEnumSerializer;

  const PaymentMethodSharePaymentMethodEnum._(String name): super(name);

  static BuiltSet<PaymentMethodSharePaymentMethodEnum> get values => _$paymentMethodSharePaymentMethodEnumValues;
  static PaymentMethodSharePaymentMethodEnum valueOf(String name) => _$paymentMethodSharePaymentMethodEnumValueOf(name);
}

