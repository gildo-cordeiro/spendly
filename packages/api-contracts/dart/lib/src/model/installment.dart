//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'installment.g.dart';

/// Installment
///
/// Properties:
/// * [amountCents] - Valor da parcela em centavos
/// * [dueDate] - Vencimento; o mês da parcela é o desta data
/// * [number] 
/// * [paid] 
@BuiltValue()
abstract class Installment implements Built<Installment, InstallmentBuilder> {
  /// Valor da parcela em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  /// Vencimento; o mês da parcela é o desta data
  @BuiltValueField(wireName: r'dueDate')
  Date get dueDate;

  @BuiltValueField(wireName: r'number')
  int get number;

  @BuiltValueField(wireName: r'paid')
  bool get paid;

  Installment._();

  factory Installment([void updates(InstallmentBuilder b)]) = _$Installment;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InstallmentBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Installment> get serializer => _$InstallmentSerializer();
}

class _$InstallmentSerializer implements PrimitiveSerializer<Installment> {
  @override
  final Iterable<Type> types = const [Installment, _$Installment];

  @override
  final String wireName = r'Installment';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Installment object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
    yield r'dueDate';
    yield serializers.serialize(
      object.dueDate,
      specifiedType: const FullType(Date),
    );
    yield r'number';
    yield serializers.serialize(
      object.number,
      specifiedType: const FullType(int),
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
    Installment object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required InstallmentBuilder result,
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
        case r'dueDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.dueDate = valueDes;
          break;
        case r'number':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.number = valueDes;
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
  Installment deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InstallmentBuilder();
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


