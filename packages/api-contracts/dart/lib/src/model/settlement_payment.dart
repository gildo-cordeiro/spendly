//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:spendly_api/src/model/settlement_person.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'settlement_payment.g.dart';

/// SettlementPayment
///
/// Properties:
/// * [amountCents] 
/// * [id] 
/// * [month] - Mês (AAAA-MM) que o acerto quita
/// * [note] 
/// * [payer] 
/// * [receiver] 
/// * [settledOn] 
@BuiltValue()
abstract class SettlementPayment implements Built<SettlementPayment, SettlementPaymentBuilder> {
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  @BuiltValueField(wireName: r'id')
  String get id;

  /// Mês (AAAA-MM) que o acerto quita
  @BuiltValueField(wireName: r'month')
  String get month;

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'payer')
  SettlementPerson get payer;

  @BuiltValueField(wireName: r'receiver')
  SettlementPerson get receiver;

  @BuiltValueField(wireName: r'settledOn')
  Date get settledOn;

  SettlementPayment._();

  factory SettlementPayment([void updates(SettlementPaymentBuilder b)]) = _$SettlementPayment;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SettlementPaymentBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SettlementPayment> get serializer => _$SettlementPaymentSerializer();
}

class _$SettlementPaymentSerializer implements PrimitiveSerializer<SettlementPayment> {
  @override
  final Iterable<Type> types = const [SettlementPayment, _$SettlementPayment];

  @override
  final String wireName = r'SettlementPayment';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SettlementPayment object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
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
    yield r'payer';
    yield serializers.serialize(
      object.payer,
      specifiedType: const FullType(SettlementPerson),
    );
    yield r'receiver';
    yield serializers.serialize(
      object.receiver,
      specifiedType: const FullType(SettlementPerson),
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
    SettlementPayment object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SettlementPaymentBuilder result,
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
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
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
        case r'payer':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SettlementPerson),
          ) as SettlementPerson;
          result.payer.replace(valueDes);
          break;
        case r'receiver':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SettlementPerson),
          ) as SettlementPerson;
          result.receiver.replace(valueDes);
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
  SettlementPayment deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SettlementPaymentBuilder();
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


