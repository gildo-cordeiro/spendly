//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'category_request.g.dart';

/// CategoryRequest
///
/// Properties:
/// * [budgetGroup] - Grupo do método 50/30/20: necessidades, desejos, poupança ou ainda sem classificação
/// * [color] 
/// * [icon] - Nome de um ícone do Material Symbols, como home ou restaurant
/// * [name] 
@BuiltValue()
abstract class CategoryRequest implements Built<CategoryRequest, CategoryRequestBuilder> {
  /// Grupo do método 50/30/20: necessidades, desejos, poupança ou ainda sem classificação
  @BuiltValueField(wireName: r'budgetGroup')
  CategoryRequestBudgetGroupEnum get budgetGroup;
  // enum budgetGroupEnum {  NEEDS,  WANTS,  SAVINGS,  UNCLASSIFIED,  };

  @BuiltValueField(wireName: r'color')
  String get color;

  /// Nome de um ícone do Material Symbols, como home ou restaurant
  @BuiltValueField(wireName: r'icon')
  String get icon;

  @BuiltValueField(wireName: r'name')
  String get name;

  CategoryRequest._();

  factory CategoryRequest([void updates(CategoryRequestBuilder b)]) = _$CategoryRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CategoryRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CategoryRequest> get serializer => _$CategoryRequestSerializer();
}

class _$CategoryRequestSerializer implements PrimitiveSerializer<CategoryRequest> {
  @override
  final Iterable<Type> types = const [CategoryRequest, _$CategoryRequest];

  @override
  final String wireName = r'CategoryRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CategoryRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'budgetGroup';
    yield serializers.serialize(
      object.budgetGroup,
      specifiedType: const FullType(CategoryRequestBudgetGroupEnum),
    );
    yield r'color';
    yield serializers.serialize(
      object.color,
      specifiedType: const FullType(String),
    );
    yield r'icon';
    yield serializers.serialize(
      object.icon,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CategoryRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CategoryRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'budgetGroup':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CategoryRequestBudgetGroupEnum),
          ) as CategoryRequestBudgetGroupEnum;
          result.budgetGroup = valueDes;
          break;
        case r'color':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.color = valueDes;
          break;
        case r'icon':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.icon = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CategoryRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CategoryRequestBuilder();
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


/// Grupo do método 50/30/20: necessidades, desejos, poupança ou ainda sem classificação
class CategoryRequestBudgetGroupEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NEEDS')
  static const CategoryRequestBudgetGroupEnum NEEDS = _$categoryRequestBudgetGroupEnum_NEEDS;
  @BuiltValueEnumConst(wireName: r'WANTS')
  static const CategoryRequestBudgetGroupEnum WANTS = _$categoryRequestBudgetGroupEnum_WANTS;
  @BuiltValueEnumConst(wireName: r'SAVINGS')
  static const CategoryRequestBudgetGroupEnum SAVINGS = _$categoryRequestBudgetGroupEnum_SAVINGS;
  @BuiltValueEnumConst(wireName: r'UNCLASSIFIED')
  static const CategoryRequestBudgetGroupEnum UNCLASSIFIED = _$categoryRequestBudgetGroupEnum_UNCLASSIFIED;

  static Serializer<CategoryRequestBudgetGroupEnum> get serializer => _$categoryRequestBudgetGroupEnumSerializer;

  const CategoryRequestBudgetGroupEnum._(String name): super(name);

  static BuiltSet<CategoryRequestBudgetGroupEnum> get values => _$categoryRequestBudgetGroupEnumValues;
  static CategoryRequestBudgetGroupEnum valueOf(String name) => _$categoryRequestBudgetGroupEnumValueOf(name);
}

