//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'settlement_payment_request.g.dart';

/// SettlementPaymentRequest
///
/// Properties:
/// * [amountCents] 
/// * [month] - Mês (AAAA-MM) que o acerto quita
/// * [note] 
/// * [payerId] - Integrante que entregou o dinheiro; o outro é quem recebeu
/// * [settledOn] 
@BuiltValue()
abstract class SettlementPaymentRequest implements Built<SettlementPaymentRequest, SettlementPaymentRequestBuilder> {
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  /// Mês (AAAA-MM) que o acerto quita
  @BuiltValueField(wireName: r'month')
  String get month;

  @BuiltValueField(wireName: r'note')
  String? get note;

  /// Integrante que entregou o dinheiro; o outro é quem recebeu
  @BuiltValueField(wireName: r'payerId')
  String get payerId;

  @BuiltValueField(wireName: r'settledOn')
  Date get settledOn;

  SettlementPaymentRequest._();

  factory SettlementPaymentRequest([void updates(SettlementPaymentRequestBuilder b)]) = _$SettlementPaymentRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SettlementPaymentRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SettlementPaymentRequest> get serializer => _$SettlementPaymentRequestSerializer();
}

class _$SettlementPaymentRequestSerializer implements PrimitiveSerializer<SettlementPaymentRequest> {
  @override
  final Iterable<Type> types = const [SettlementPaymentRequest, _$SettlementPaymentRequest];

  @override
  final String wireName = r'SettlementPaymentRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SettlementPaymentRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
    yield r'month';
    yield serializers.serialize(
      object.month,
      specifiedType: const FullType(String),
    );
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType(String),
      );
    }
    yield r'payerId';
    yield serializers.serialize(
      object.payerId,
      specifiedType: const FullType(String),
    );
    yield r'settledOn';
    yield serializers.serialize(
      object.settledOn,
      specifiedType: const FullType(Date),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SettlementPaymentRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SettlementPaymentRequestBuilder result,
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
        case r'month':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.month = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'payerId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.payerId = valueDes;
          break;
        case r'settledOn':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.settledOn = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SettlementPaymentRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SettlementPaymentRequestBuilder();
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


