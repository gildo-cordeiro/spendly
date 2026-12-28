//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/pending_income.dart';
import 'package:spendly_api/src/model/payable.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'spendable.g.dart';

/// Saldo da conta menos o que vence até o dia antes do próximo salário que ainda não caiu e menos o que falta guardar no mês pelo plano de poupança
///
/// Properties:
/// * [accountBalanceCents] - Saldo da conta hoje, em centavos: ponto de partida mais receitas, menos pagamentos e metas
/// * [payableCents] - Soma do que vence até essa data e não foi pago, em centavos
/// * [payables] 
/// * [pendingReceipts] - Receitas que vencem nos próximos dias e podem já ter caído
/// * [savingsMissingCents] - O que falta guardar no mês para cumprir o plano de poupança, sem contar rendimento, em centavos
/// * [spendableCents] - Quanto pode gastar, em centavos; negativo quando falta dinheiro
/// * [until] - Último dia considerado: o dia antes do próximo salário que ainda não caiu
@BuiltValue()
abstract class Spendable implements Built<Spendable, SpendableBuilder> {
  /// Saldo da conta hoje, em centavos: ponto de partida mais receitas, menos pagamentos e metas
  @BuiltValueField(wireName: r'accountBalanceCents')
  int get accountBalanceCents;

  /// Soma do que vence até essa data e não foi pago, em centavos
  @BuiltValueField(wireName: r'payableCents')
  int get payableCents;

  @BuiltValueField(wireName: r'payables')
  BuiltList<Payable> get payables;

  /// Receitas que vencem nos próximos dias e podem já ter caído
  @BuiltValueField(wireName: r'pendingReceipts')
  BuiltList<PendingIncome> get pendingReceipts;

  /// O que falta guardar no mês para cumprir o plano de poupança, sem contar rendimento, em centavos
  @BuiltValueField(wireName: r'savingsMissingCents')
  int get savingsMissingCents;

  /// Quanto pode gastar, em centavos; negativo quando falta dinheiro
  @BuiltValueField(wireName: r'spendableCents')
  int get spendableCents;

  /// Último dia considerado: o dia antes do próximo salário que ainda não caiu
  @BuiltValueField(wireName: r'until')
  Date get until;

  Spendable._();

  factory Spendable([void updates(SpendableBuilder b)]) = _$Spendable;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SpendableBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Spendable> get serializer => _$SpendableSerializer();
}

class _$SpendableSerializer implements PrimitiveSerializer<Spendable> {
  @override
  final Iterable<Type> types = const [Spendable, _$Spendable];

  @override
  final String wireName = r'Spendable';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Spendable object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'accountBalanceCents';
    yield serializers.serialize(
      object.accountBalanceCents,
      specifiedType: const FullType(int),
    );
    yield r'payableCents';
    yield serializers.serialize(
      object.payableCents,
      specifiedType: const FullType(int),
    );
    yield r'payables';
    yield serializers.serialize(
      object.payables,
      specifiedType: const FullType(BuiltList, [FullType(Payable)]),
    );
    yield r'pendingReceipts';
    yield serializers.serialize(
      object.pendingReceipts,
      specifiedType: const FullType(BuiltList, [FullType(PendingIncome)]),
    );
    yield r'savingsMissingCents';
    yield serializers.serialize(
      object.savingsMissingCents,
      specifiedType: const FullType(int),
    );
    yield r'spendableCents';
    yield serializers.serialize(
      object.spendableCents,
      specifiedType: const FullType(int),
    );
    yield r'until';
    yield serializers.serialize(
      object.until,
      specifiedType: const FullType(Date),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Spendable object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SpendableBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'accountBalanceCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.accountBalanceCents = valueDes;
          break;
        case r'payableCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.payableCents = valueDes;
          break;
        case r'payables':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Payable)]),
          ) as BuiltList<Payable>;
          result.payables.replace(valueDes);
          break;
        case r'pendingReceipts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PendingIncome)]),
          ) as BuiltList<PendingIncome>;
          result.pendingReceipts.replace(valueDes);
          break;
        case r'savingsMissingCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.savingsMissingCents = valueDes;
          break;
        case r'spendableCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.spendableCents = valueDes;
          break;
        case r'until':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.until = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Spendable deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SpendableBuilder();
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


