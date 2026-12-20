//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/category_share.dart';
import 'package:spendly_api/src/model/payment_method_share.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'month_distribution.g.dart';

/// MonthDistribution
///
/// Properties:
/// * [byCategory] - Categorias com gasto no mês, da maior para a menor
/// * [byPaymentMethod] - As cinco formas de pagamento, sempre presentes
/// * [month] 
/// * [totalCents] - Soma das parcelas que vencem no mês, em centavos
@BuiltValue()
abstract class MonthDistribution implements Built<MonthDistribution, MonthDistributionBuilder> {
  /// Categorias com gasto no mês, da maior para a menor
  @BuiltValueField(wireName: r'byCategory')
  BuiltList<CategoryShare> get byCategory;

  /// As cinco formas de pagamento, sempre presentes
  @BuiltValueField(wireName: r'byPaymentMethod')
  BuiltList<PaymentMethodShare> get byPaymentMethod;

  @BuiltValueField(wireName: r'month')
  String get month;

  /// Soma das parcelas que vencem no mês, em centavos
  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  MonthDistribution._();

  factory MonthDistribution([void updates(MonthDistributionBuilder b)]) = _$MonthDistribution;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MonthDistributionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MonthDistribution> get serializer => _$MonthDistributionSerializer();
}

class _$MonthDistributionSerializer implements PrimitiveSerializer<MonthDistribution> {
  @override
  final Iterable<Type> types = const [MonthDistribution, _$MonthDistribution];

  @override
  final String wireName = r'MonthDistribution';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MonthDistribution object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'byCategory';
    yield serializers.serialize(
      object.byCategory,
      specifiedType: const FullType(BuiltList, [FullType(CategoryShare)]),
    );
    yield r'byPaymentMethod';
    yield serializers.serialize(
      object.byPaymentMethod,
      specifiedType: const FullType(BuiltList, [FullType(PaymentMethodShare)]),
    );
    yield r'month';
    yield serializers.serialize(
      object.month,
      specifiedType: const FullType(String),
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
    MonthDistribution object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MonthDistributionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'byCategory':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CategoryShare)]),
          ) as BuiltList<CategoryShare>;
          result.byCategory.replace(valueDes);
          break;
        case r'byPaymentMethod':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PaymentMethodShare)]),
          ) as BuiltList<PaymentMethodShare>;
          result.byPaymentMethod.replace(valueDes);
          break;
        case r'month':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.month = valueDes;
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
  MonthDistribution deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MonthDistributionBuilder();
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


