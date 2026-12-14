//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/category.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'category_share.g.dart';

/// CategoryShare
///
/// Properties:
/// * [category] 
/// * [shareBasisPoints] - Participação no total do mês em pontos-base (10000 = 100%); as participações da lista somam 10000
/// * [totalCents] 
@BuiltValue()
abstract class CategoryShare implements Built<CategoryShare, CategoryShareBuilder> {
  @BuiltValueField(wireName: r'category')
  Category get category;

  /// Participação no total do mês em pontos-base (10000 = 100%); as participações da lista somam 10000
  @BuiltValueField(wireName: r'shareBasisPoints')
  int get shareBasisPoints;

  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  CategoryShare._();

  factory CategoryShare([void updates(CategoryShareBuilder b)]) = _$CategoryShare;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CategoryShareBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CategoryShare> get serializer => _$CategoryShareSerializer();
}

class _$CategoryShareSerializer implements PrimitiveSerializer<CategoryShare> {
  @override
  final Iterable<Type> types = const [CategoryShare, _$CategoryShare];

  @override
  final String wireName = r'CategoryShare';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CategoryShare object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'category';
    yield serializers.serialize(
      object.category,
      specifiedType: const FullType(Category),
    );
    yield r'shareBasisPoints';
    yield serializers.serialize(
      object.shareBasisPoints,
      specifiedType: const FullType(int),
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
    CategoryShare object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CategoryShareBuilder result,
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
        case r'shareBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.shareBasisPoints = valueDes;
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
  CategoryShare deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CategoryShareBuilder();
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


