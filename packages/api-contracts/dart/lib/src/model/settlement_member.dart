//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/settlement_person.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'settlement_member.g.dart';

/// SettlementMember
///
/// Properties:
/// * [balanceCents] - Saldo do mês já com os acertos: positivo a receber, negativo a pagar
/// * [paidCents] - Quanto pagou das despesas do casal no mês, em centavos
/// * [person] 
/// * [settledCents] - Acertos do mês: positivo quando entregou dinheiro ao outro, negativo quando recebeu
/// * [shareBasisPoints] - Parte dele na divisão, em pontos-base
/// * [shareCents] - Parte dele no total do mês, em centavos
@BuiltValue()
abstract class SettlementMember implements Built<SettlementMember, SettlementMemberBuilder> {
  /// Saldo do mês já com os acertos: positivo a receber, negativo a pagar
  @BuiltValueField(wireName: r'balanceCents')
  int get balanceCents;

  /// Quanto pagou das despesas do casal no mês, em centavos
  @BuiltValueField(wireName: r'paidCents')
  int get paidCents;

  @BuiltValueField(wireName: r'person')
  SettlementPerson get person;

  /// Acertos do mês: positivo quando entregou dinheiro ao outro, negativo quando recebeu
  @BuiltValueField(wireName: r'settledCents')
  int get settledCents;

  /// Parte dele na divisão, em pontos-base
  @BuiltValueField(wireName: r'shareBasisPoints')
  int get shareBasisPoints;

  /// Parte dele no total do mês, em centavos
  @BuiltValueField(wireName: r'shareCents')
  int get shareCents;

  SettlementMember._();

  factory SettlementMember([void updates(SettlementMemberBuilder b)]) = _$SettlementMember;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SettlementMemberBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SettlementMember> get serializer => _$SettlementMemberSerializer();
}

class _$SettlementMemberSerializer implements PrimitiveSerializer<SettlementMember> {
  @override
  final Iterable<Type> types = const [SettlementMember, _$SettlementMember];

  @override
  final String wireName = r'SettlementMember';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SettlementMember object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'balanceCents';
    yield serializers.serialize(
      object.balanceCents,
      specifiedType: const FullType(int),
    );
    yield r'paidCents';
    yield serializers.serialize(
      object.paidCents,
      specifiedType: const FullType(int),
    );
    yield r'person';
    yield serializers.serialize(
      object.person,
      specifiedType: const FullType(SettlementPerson),
    );
    yield r'settledCents';
    yield serializers.serialize(
      object.settledCents,
      specifiedType: const FullType(int),
    );
    yield r'shareBasisPoints';
    yield serializers.serialize(
      object.shareBasisPoints,
      specifiedType: const FullType(int),
    );
    yield r'shareCents';
    yield serializers.serialize(
      object.shareCents,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SettlementMember object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SettlementMemberBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'balanceCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.balanceCents = valueDes;
          break;
        case r'paidCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.paidCents = valueDes;
          break;
        case r'person':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SettlementPerson),
          ) as SettlementPerson;
          result.person.replace(valueDes);
          break;
        case r'settledCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.settledCents = valueDes;
          break;
        case r'shareBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.shareBasisPoints = valueDes;
          break;
        case r'shareCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.shareCents = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SettlementMember deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SettlementMemberBuilder();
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


