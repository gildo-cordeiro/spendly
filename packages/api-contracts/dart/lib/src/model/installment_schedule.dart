//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/schedule_purchase.dart';
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/schedule_month.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'installment_schedule.g.dart';

/// InstallmentSchedule
///
/// Properties:
/// * [from] 
/// * [months] - Um item por mês do período, inclusive os sem parcelas, em ordem
/// * [purchases] - Compras parceladas com parcela pendente a partir do mês inicial, da que acaba antes para a que acaba depois
@BuiltValue()
abstract class InstallmentSchedule implements Built<InstallmentSchedule, InstallmentScheduleBuilder> {
  @BuiltValueField(wireName: r'from')
  String get from;

  /// Um item por mês do período, inclusive os sem parcelas, em ordem
  @BuiltValueField(wireName: r'months')
  BuiltList<ScheduleMonth> get months;

  /// Compras parceladas com parcela pendente a partir do mês inicial, da que acaba antes para a que acaba depois
  @BuiltValueField(wireName: r'purchases')
  BuiltList<SchedulePurchase> get purchases;

  InstallmentSchedule._();

  factory InstallmentSchedule([void updates(InstallmentScheduleBuilder b)]) = _$InstallmentSchedule;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InstallmentScheduleBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<InstallmentSchedule> get serializer => _$InstallmentScheduleSerializer();
}

class _$InstallmentScheduleSerializer implements PrimitiveSerializer<InstallmentSchedule> {
  @override
  final Iterable<Type> types = const [InstallmentSchedule, _$InstallmentSchedule];

  @override
  final String wireName = r'InstallmentSchedule';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InstallmentSchedule object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'from';
    yield serializers.serialize(
      object.from,
      specifiedType: const FullType(String),
    );
    yield r'months';
    yield serializers.serialize(
      object.months,
      specifiedType: const FullType(BuiltList, [FullType(ScheduleMonth)]),
    );
    yield r'purchases';
    yield serializers.serialize(
      object.purchases,
      specifiedType: const FullType(BuiltList, [FullType(SchedulePurchase)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    InstallmentSchedule object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required InstallmentScheduleBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'from':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.from = valueDes;
          break;
        case r'months':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ScheduleMonth)]),
          ) as BuiltList<ScheduleMonth>;
          result.months.replace(valueDes);
          break;
        case r'purchases':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(SchedulePurchase)]),
          ) as BuiltList<SchedulePurchase>;
          result.purchases.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  InstallmentSchedule deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InstallmentScheduleBuilder();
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


