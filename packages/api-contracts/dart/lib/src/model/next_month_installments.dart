//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/installment_purchase.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'next_month_installments.g.dart';

/// NextMonthInstallments
///
/// Properties:
/// * [purchases] 
/// * [totalCents] - Soma das parcelas pendentes que vencem no mês seguinte, em centavos
@BuiltValue()
abstract class NextMonthInstallments implements Built<NextMonthInstallments, NextMonthInstallmentsBuilder> {
  @BuiltValueField(wireName: r'purchases')
  BuiltList<InstallmentPurchase> get purchases;

  /// Soma das parcelas pendentes que vencem no mês seguinte, em centavos
  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  NextMonthInstallments._();

  factory NextMonthInstallments([void updates(NextMonthInstallmentsBuilder b)]) = _$NextMonthInstallments;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NextMonthInstallmentsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NextMonthInstallments> get serializer => _$NextMonthInstallmentsSerializer();
}

class _$NextMonthInstallmentsSerializer implements PrimitiveSerializer<NextMonthInstallments> {
  @override
  final Iterable<Type> types = const [NextMonthInstallments, _$NextMonthInstallments];

  @override
  final String wireName = r'NextMonthInstallments';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NextMonthInstallments object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'purchases';
    yield serializers.serialize(
      object.purchases,
      specifiedType: const FullType(BuiltList, [FullType(InstallmentPurchase)]),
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
    NextMonthInstallments object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required NextMonthInstallmentsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'purchases':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(InstallmentPurchase)]),
          ) as BuiltList<InstallmentPurchase>;
          result.purchases.replace(valueDes);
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
  NextMonthInstallments deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NextMonthInstallmentsBuilder();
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


