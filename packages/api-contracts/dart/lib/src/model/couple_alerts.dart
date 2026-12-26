//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'couple_alerts.g.dart';

/// CoupleAlerts
///
/// Properties:
/// * [categoryLimits] - Avisar quando uma categoria com limite chegar a 80% ou estourar
/// * [enabled] - Liga ou desliga todos os avisos do casal neste usuário
/// * [expenses] - Avisar quando o par lançar uma despesa no Casal
/// * [incomes] - Avisar quando o par lançar uma receita no Casal
/// * [invoices] - Avisar quando o par marcar uma fatura do Casal como paga
/// * [reserveYield] - Avisar quando o rendimento mensal da reserva for lançado
/// * [showAmount] - Mostrar o valor no texto do aviso
@BuiltValue()
abstract class CoupleAlerts implements Built<CoupleAlerts, CoupleAlertsBuilder> {
  /// Avisar quando uma categoria com limite chegar a 80% ou estourar
  @BuiltValueField(wireName: r'categoryLimits')
  bool get categoryLimits;

  /// Liga ou desliga todos os avisos do casal neste usuário
  @BuiltValueField(wireName: r'enabled')
  bool get enabled;

  /// Avisar quando o par lançar uma despesa no Casal
  @BuiltValueField(wireName: r'expenses')
  bool get expenses;

  /// Avisar quando o par lançar uma receita no Casal
  @BuiltValueField(wireName: r'incomes')
  bool get incomes;

  /// Avisar quando o par marcar uma fatura do Casal como paga
  @BuiltValueField(wireName: r'invoices')
  bool get invoices;

  /// Avisar quando o rendimento mensal da reserva for lançado
  @BuiltValueField(wireName: r'reserveYield')
  bool get reserveYield;

  /// Mostrar o valor no texto do aviso
  @BuiltValueField(wireName: r'showAmount')
  bool get showAmount;

  CoupleAlerts._();

  factory CoupleAlerts([void updates(CoupleAlertsBuilder b)]) = _$CoupleAlerts;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CoupleAlertsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CoupleAlerts> get serializer => _$CoupleAlertsSerializer();
}

class _$CoupleAlertsSerializer implements PrimitiveSerializer<CoupleAlerts> {
  @override
  final Iterable<Type> types = const [CoupleAlerts, _$CoupleAlerts];

  @override
  final String wireName = r'CoupleAlerts';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CoupleAlerts object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'categoryLimits';
    yield serializers.serialize(
      object.categoryLimits,
      specifiedType: const FullType(bool),
    );
    yield r'enabled';
    yield serializers.serialize(
      object.enabled,
      specifiedType: const FullType(bool),
    );
    yield r'expenses';
    yield serializers.serialize(
      object.expenses,
      specifiedType: const FullType(bool),
    );
    yield r'incomes';
    yield serializers.serialize(
      object.incomes,
      specifiedType: const FullType(bool),
    );
    yield r'invoices';
    yield serializers.serialize(
      object.invoices,
      specifiedType: const FullType(bool),
    );
    yield r'reserveYield';
    yield serializers.serialize(
      object.reserveYield,
      specifiedType: const FullType(bool),
    );
    yield r'showAmount';
    yield serializers.serialize(
      object.showAmount,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CoupleAlerts object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CoupleAlertsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'categoryLimits':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.categoryLimits = valueDes;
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
            specifiedType: const FullType(bool),
          ) as bool;
          result.expenses = valueDes;
          break;
        case r'incomes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.incomes = valueDes;
          break;
        case r'invoices':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.invoices = valueDes;
          break;
        case r'reserveYield':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.reserveYield = valueDes;
          break;
        case r'showAmount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.showAmount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CoupleAlerts deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CoupleAlertsBuilder();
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


