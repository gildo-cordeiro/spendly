//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/pending_income.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'account_balance.g.dart';

/// AccountBalance
///
/// Properties:
/// * [configured] - Se o ponto de partida do saldo da conta já foi informado
/// * [futureIncomes] - Receitas com data futura ainda não recebidas, para o usuário dizer quais já caíram
@BuiltValue()
abstract class AccountBalance implements Built<AccountBalance, AccountBalanceBuilder> {
  /// Se o ponto de partida do saldo da conta já foi informado
  @BuiltValueField(wireName: r'configured')
  bool get configured;

  /// Receitas com data futura ainda não recebidas, para o usuário dizer quais já caíram
  @BuiltValueField(wireName: r'futureIncomes')
  BuiltList<PendingIncome> get futureIncomes;

  AccountBalance._();

  factory AccountBalance([void updates(AccountBalanceBuilder b)]) = _$AccountBalance;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AccountBalanceBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AccountBalance> get serializer => _$AccountBalanceSerializer();
}

class _$AccountBalanceSerializer implements PrimitiveSerializer<AccountBalance> {
  @override
  final Iterable<Type> types = const [AccountBalance, _$AccountBalance];

  @override
  final String wireName = r'AccountBalance';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AccountBalance object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'configured';
    yield serializers.serialize(
      object.configured,
      specifiedType: const FullType(bool),
    );
    yield r'futureIncomes';
    yield serializers.serialize(
      object.futureIncomes,
      specifiedType: const FullType(BuiltList, [FullType(PendingIncome)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AccountBalance object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AccountBalanceBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'configured':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.configured = valueDes;
          break;
        case r'futureIncomes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PendingIncome)]),
          ) as BuiltList<PendingIncome>;
          result.futureIncomes.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AccountBalance deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AccountBalanceBuilder();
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


