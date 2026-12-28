//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'month_point.g.dart';

/// MonthPoint
///
/// Properties:
/// * [balanceCents] - Receitas menos despesas e menos o guardado nas metas do mês, em centavos; nulo com o controle desligado
/// * [expensesCents] - Soma das parcelas que vencem no mês, em centavos
/// * [goalTransfersCents] - Guardado nas metas menos retirado delas no mês, em centavos; negativo quando saiu mais do que entrou
/// * [incomeCents] - Receitas com mês de referência igual ao mês, em centavos; nulo com o controle de receitas desligado
/// * [month] 
/// * [paidCents] - Parte das despesas do mês já marcada como paga, em centavos
@BuiltValue()
abstract class MonthPoint implements Built<MonthPoint, MonthPointBuilder> {
  /// Receitas menos despesas e menos o guardado nas metas do mês, em centavos; nulo com o controle desligado
  @BuiltValueField(wireName: r'balanceCents')
  int? get balanceCents;

  /// Soma das parcelas que vencem no mês, em centavos
  @BuiltValueField(wireName: r'expensesCents')
  int get expensesCents;

  /// Guardado nas metas menos retirado delas no mês, em centavos; negativo quando saiu mais do que entrou
  @BuiltValueField(wireName: r'goalTransfersCents')
  int get goalTransfersCents;

  /// Receitas com mês de referência igual ao mês, em centavos; nulo com o controle de receitas desligado
  @BuiltValueField(wireName: r'incomeCents')
  int? get incomeCents;

  @BuiltValueField(wireName: r'month')
  String get month;

  /// Parte das despesas do mês já marcada como paga, em centavos
  @BuiltValueField(wireName: r'paidCents')
  int get paidCents;

  MonthPoint._();

  factory MonthPoint([void updates(MonthPointBuilder b)]) = _$MonthPoint;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MonthPointBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MonthPoint> get serializer => _$MonthPointSerializer();
}

class _$MonthPointSerializer implements PrimitiveSerializer<MonthPoint> {
  @override
  final Iterable<Type> types = const [MonthPoint, _$MonthPoint];

  @override
  final String wireName = r'MonthPoint';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MonthPoint object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.balanceCents != null) {
      yield r'balanceCents';
      yield serializers.serialize(
        object.balanceCents,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'expensesCents';
    yield serializers.serialize(
      object.expensesCents,
      specifiedType: const FullType(int),
    );
    yield r'goalTransfersCents';
    yield serializers.serialize(
      object.goalTransfersCents,
      specifiedType: const FullType(int),
    );
    if (object.incomeCents != null) {
      yield r'incomeCents';
      yield serializers.serialize(
        object.incomeCents,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'month';
    yield serializers.serialize(
      object.month,
      specifiedType: const FullType(String),
    );
    yield r'paidCents';
    yield serializers.serialize(
      object.paidCents,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MonthPoint object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MonthPointBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'balanceCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.balanceCents = valueDes;
          break;
        case r'expensesCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expensesCents = valueDes;
          break;
        case r'goalTransfersCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.goalTransfersCents = valueDes;
          break;
        case r'incomeCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.incomeCents = valueDes;
          break;
        case r'month':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.month = valueDes;
          break;
        case r'paidCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.paidCents = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MonthPoint deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MonthPointBuilder();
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


