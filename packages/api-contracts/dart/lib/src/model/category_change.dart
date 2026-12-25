//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/category.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'category_change.g.dart';

/// CategoryChange
///
/// Properties:
/// * [category] 
/// * [changeBasisPoints] - Variação sobre o mês anterior em pontos-base (10000 = 100%); ausente quando o mês anterior não teve gasto
/// * [differenceCents] - Mês menos mês anterior, em centavos; negativo quando o gasto caiu
/// * [previousTotalCents] - Mesma soma no mês anterior, em centavos
/// * [totalCents] - Soma das parcelas da categoria que vencem no mês, em centavos
/// * [trend] - UP, DOWN, SAME, NEW (sem gasto no mês anterior) ou NONE (sem gasto no mês)
@BuiltValue()
abstract class CategoryChange implements Built<CategoryChange, CategoryChangeBuilder> {
  @BuiltValueField(wireName: r'category')
  Category get category;

  /// Variação sobre o mês anterior em pontos-base (10000 = 100%); ausente quando o mês anterior não teve gasto
  @BuiltValueField(wireName: r'changeBasisPoints')
  int? get changeBasisPoints;

  /// Mês menos mês anterior, em centavos; negativo quando o gasto caiu
  @BuiltValueField(wireName: r'differenceCents')
  int get differenceCents;

  /// Mesma soma no mês anterior, em centavos
  @BuiltValueField(wireName: r'previousTotalCents')
  int get previousTotalCents;

  /// Soma das parcelas da categoria que vencem no mês, em centavos
  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  /// UP, DOWN, SAME, NEW (sem gasto no mês anterior) ou NONE (sem gasto no mês)
  @BuiltValueField(wireName: r'trend')
  CategoryChangeTrendEnum get trend;
  // enum trendEnum {  UP,  DOWN,  SAME,  NEW,  NONE,  };

  CategoryChange._();

  factory CategoryChange([void updates(CategoryChangeBuilder b)]) = _$CategoryChange;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CategoryChangeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CategoryChange> get serializer => _$CategoryChangeSerializer();
}

class _$CategoryChangeSerializer implements PrimitiveSerializer<CategoryChange> {
  @override
  final Iterable<Type> types = const [CategoryChange, _$CategoryChange];

  @override
  final String wireName = r'CategoryChange';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CategoryChange object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'category';
    yield serializers.serialize(
      object.category,
      specifiedType: const FullType(Category),
    );
    if (object.changeBasisPoints != null) {
      yield r'changeBasisPoints';
      yield serializers.serialize(
        object.changeBasisPoints,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'differenceCents';
    yield serializers.serialize(
      object.differenceCents,
      specifiedType: const FullType(int),
    );
    yield r'previousTotalCents';
    yield serializers.serialize(
      object.previousTotalCents,
      specifiedType: const FullType(int),
    );
    yield r'totalCents';
    yield serializers.serialize(
      object.totalCents,
      specifiedType: const FullType(int),
    );
    yield r'trend';
    yield serializers.serialize(
      object.trend,
      specifiedType: const FullType(CategoryChangeTrendEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CategoryChange object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CategoryChangeBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Category),
          ) as Category;
          result.category.replace(valueDes);
          break;
        case r'changeBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.changeBasisPoints = valueDes;
          break;
        case r'differenceCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.differenceCents = valueDes;
          break;
        case r'previousTotalCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.previousTotalCents = valueDes;
          break;
        case r'totalCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.totalCents = valueDes;
          break;
        case r'trend':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CategoryChangeTrendEnum),
          ) as CategoryChangeTrendEnum;
          result.trend = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CategoryChange deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CategoryChangeBuilder();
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


/// UP, DOWN, SAME, NEW (sem gasto no mês anterior) ou NONE (sem gasto no mês)
class CategoryChangeTrendEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'UP')
  static const CategoryChangeTrendEnum UP = _$categoryChangeTrendEnum_UP;
  @BuiltValueEnumConst(wireName: r'DOWN')
  static const CategoryChangeTrendEnum DOWN = _$categoryChangeTrendEnum_DOWN;
  @BuiltValueEnumConst(wireName: r'SAME')
  static const CategoryChangeTrendEnum SAME = _$categoryChangeTrendEnum_SAME;
  @BuiltValueEnumConst(wireName: r'NEW')
  static const CategoryChangeTrendEnum NEW = _$categoryChangeTrendEnum_NEW;
  @BuiltValueEnumConst(wireName: r'NONE')
  static const CategoryChangeTrendEnum NONE = _$categoryChangeTrendEnum_NONE;

  static Serializer<CategoryChangeTrendEnum> get serializer => _$categoryChangeTrendEnumSerializer;

  const CategoryChangeTrendEnum._(String name): super(name);

  static BuiltSet<CategoryChangeTrendEnum> get values => _$categoryChangeTrendEnumValues;
  static CategoryChangeTrendEnum valueOf(String name) => _$categoryChangeTrendEnumValueOf(name);
}

