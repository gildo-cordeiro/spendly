//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'budget_status.g.dart';

/// Teto de gastos do mês: necessidades mais desejos do planejamento 50/30/20
///
/// Properties:
/// * [amountCents] - Teto de gastos do mês em centavos
/// * [balanceCents] - Teto menos os gastos fora da poupança, em centavos; negativo quando estourou
/// * [usedBasisPoints] - Parte do teto usada em pontos-base (10000 = 100%); passa de 10000 se estourou
@BuiltValue()
abstract class BudgetStatus implements Built<BudgetStatus, BudgetStatusBuilder> {
  /// Teto de gastos do mês em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  /// Teto menos os gastos fora da poupança, em centavos; negativo quando estourou
  @BuiltValueField(wireName: r'balanceCents')
  int get balanceCents;

  /// Parte do teto usada em pontos-base (10000 = 100%); passa de 10000 se estourou
  @BuiltValueField(wireName: r'usedBasisPoints')
  int get usedBasisPoints;

  BudgetStatus._();

  factory BudgetStatus([void updates(BudgetStatusBuilder b)]) = _$BudgetStatus;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BudgetStatusBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BudgetStatus> get serializer => _$BudgetStatusSerializer();
}

class _$BudgetStatusSerializer implements PrimitiveSerializer<BudgetStatus> {
  @override
  final Iterable<Type> types = const [BudgetStatus, _$BudgetStatus];

  @override
  final String wireName = r'BudgetStatus';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BudgetStatus object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
    yield r'balanceCents';
    yield serializers.serialize(
      object.balanceCents,
      specifiedType: const FullType(int),
    );
    yield r'usedBasisPoints';
    yield serializers.serialize(
      object.usedBasisPoints,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BudgetStatus object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BudgetStatusBuilder result,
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
        case r'balanceCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.balanceCents = valueDes;
          break;
        case r'usedBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.usedBasisPoints = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BudgetStatus deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BudgetStatusBuilder();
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


