//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/settlement_member.dart';
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/settlement_rule.dart';
import 'package:spendly_api/src/model/settlement_expense.dart';
import 'package:spendly_api/src/model/settlement_payment.dart';
import 'package:spendly_api/src/model/settlement_person.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'settlement.g.dart';

/// Acerto de contas do casal em um mês
///
/// Properties:
/// * [creditor] 
/// * [debtor] 
/// * [enabled] - Falso quando o casal desligou o acerto; nesse caso members e expenses vêm vazios
/// * [expenses] 
/// * [members] - Os dois integrantes com o saldo de cada um; vazio com o acerto desligado ou com só um integrante
/// * [month] 
/// * [owedCents] - Quanto o devedor ainda deve ao credor, em centavos; zero quando está tudo acertado
/// * [payments] - Acertos registrados, do mais recente ao mais antigo, de todos os meses
/// * [people] - Integrantes atuais da conta compartilhada
/// * [rule] 
/// * [totalCents] - Total das despesas do casal no mês, em centavos
@BuiltValue()
abstract class Settlement implements Built<Settlement, SettlementBuilder> {
  @BuiltValueField(wireName: r'creditor')
  SettlementPerson? get creditor;

  @BuiltValueField(wireName: r'debtor')
  SettlementPerson? get debtor;

  /// Falso quando o casal desligou o acerto; nesse caso members e expenses vêm vazios
  @BuiltValueField(wireName: r'enabled')
  bool get enabled;

  @BuiltValueField(wireName: r'expenses')
  BuiltList<SettlementExpense> get expenses;

  /// Os dois integrantes com o saldo de cada um; vazio com o acerto desligado ou com só um integrante
  @BuiltValueField(wireName: r'members')
  BuiltList<SettlementMember> get members;

  @BuiltValueField(wireName: r'month')
  String get month;

  /// Quanto o devedor ainda deve ao credor, em centavos; zero quando está tudo acertado
  @BuiltValueField(wireName: r'owedCents')
  int get owedCents;

  /// Acertos registrados, do mais recente ao mais antigo, de todos os meses
  @BuiltValueField(wireName: r'payments')
  BuiltList<SettlementPayment> get payments;

  /// Integrantes atuais da conta compartilhada
  @BuiltValueField(wireName: r'people')
  BuiltList<SettlementPerson> get people;

  @BuiltValueField(wireName: r'rule')
  SettlementRule get rule;

  /// Total das despesas do casal no mês, em centavos
  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  Settlement._();

  factory Settlement([void updates(SettlementBuilder b)]) = _$Settlement;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SettlementBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Settlement> get serializer => _$SettlementSerializer();
}

class _$SettlementSerializer implements PrimitiveSerializer<Settlement> {
  @override
  final Iterable<Type> types = const [Settlement, _$Settlement];

  @override
  final String wireName = r'Settlement';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Settlement object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.creditor != null) {
      yield r'creditor';
      yield serializers.serialize(
        object.creditor,
        specifiedType: const FullType(SettlementPerson),
      );
    }
    if (object.debtor != null) {
      yield r'debtor';
      yield serializers.serialize(
        object.debtor,
        specifiedType: const FullType(SettlementPerson),
      );
    }
    yield r'enabled';
    yield serializers.serialize(
      object.enabled,
      specifiedType: const FullType(bool),
    );
    yield r'expenses';
    yield serializers.serialize(
      object.expenses,
      specifiedType: const FullType(BuiltList, [FullType(SettlementExpense)]),
    );
    yield r'members';
    yield serializers.serialize(
      object.members,
      specifiedType: const FullType(BuiltList, [FullType(SettlementMember)]),
    );
    yield r'month';
    yield serializers.serialize(
      object.month,
      specifiedType: const FullType(String),
    );
    yield r'owedCents';
    yield serializers.serialize(
      object.owedCents,
      specifiedType: const FullType(int),
    );
    yield r'payments';
    yield serializers.serialize(
      object.payments,
      specifiedType: const FullType(BuiltList, [FullType(SettlementPayment)]),
    );
    yield r'people';
    yield serializers.serialize(
      object.people,
      specifiedType: const FullType(BuiltList, [FullType(SettlementPerson)]),
    );
    yield r'rule';
    yield serializers.serialize(
      object.rule,
      specifiedType: const FullType(SettlementRule),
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
    Settlement object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SettlementBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'creditor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(SettlementPerson),
          ) as SettlementPerson?;
          if (valueDes == null) continue;
          result.creditor.replace(valueDes);
          break;
        case r'debtor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(SettlementPerson),
          ) as SettlementPerson?;
          if (valueDes == null) continue;
          result.debtor.replace(valueDes);
          break;
        case r'enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.enabled = valueDes;
          break;
        case r'expenses':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(SettlementExpense)]),
          ) as BuiltList<SettlementExpense>;
          result.expenses.replace(valueDes);
          break;
        case r'members':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(SettlementMember)]),
          ) as BuiltList<SettlementMember>;
          result.members.replace(valueDes);
          break;
        case r'month':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.month = valueDes;
          break;
        case r'owedCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.owedCents = valueDes;
          break;
        case r'payments':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(SettlementPayment)]),
          ) as BuiltList<SettlementPayment>;
          result.payments.replace(valueDes);
          break;
        case r'people':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(SettlementPerson)]),
          ) as BuiltList<SettlementPerson>;
          result.people.replace(valueDes);
          break;
        case r'rule':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SettlementRule),
          ) as SettlementRule;
          result.rule.replace(valueDes);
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
  Settlement deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SettlementBuilder();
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


