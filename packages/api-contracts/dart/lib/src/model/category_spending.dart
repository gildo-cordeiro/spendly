//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/category.dart';
import 'package:spendly_api/src/model/category_limit.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'category_spending.g.dart';

/// CategorySpending
///
/// Properties:
/// * [category] 
/// * [limit] - Uso do limite mensal; ausente quando a categoria não tem limite
/// * [totalCents] - Soma das parcelas da categoria que vencem no mês, em centavos
@BuiltValue()
abstract class CategorySpending implements Built<CategorySpending, CategorySpendingBuilder> {
  @BuiltValueField(wireName: r'category')
  Category get category;

  /// Uso do limite mensal; ausente quando a categoria não tem limite
  @BuiltValueField(wireName: r'limit')
  CategoryLimit? get limit;

  /// Soma das parcelas da categoria que vencem no mês, em centavos
  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  CategorySpending._();

  factory CategorySpending([void updates(CategorySpendingBuilder b)]) = _$CategorySpending;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CategorySpendingBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CategorySpending> get serializer => _$CategorySpendingSerializer();
}

class _$CategorySpendingSerializer implements PrimitiveSerializer<CategorySpending> {
  @override
  final Iterable<Type> types = const [CategorySpending, _$CategorySpending];

  @override
  final String wireName = r'CategorySpending';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CategorySpending object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'category';
    yield serializers.serialize(
      object.category,
      specifiedType: const FullType(Category),
    );
    if (object.limit != null) {
      yield r'limit';
      yield serializers.serialize(
        object.limit,
        specifiedType: const FullType(CategoryLimit),
      );
    }
    yield r'totalCents';
    yield serializers.serialize(
      object.totalCents,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CategorySpending object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CategorySpendingBuilder result,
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
        case r'limit':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(CategoryLimit),
          ) as CategoryLimit?;
          if (valueDes == null) continue;
          result.limit.replace(valueDes);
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
  CategorySpending deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CategorySpendingBuilder();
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


