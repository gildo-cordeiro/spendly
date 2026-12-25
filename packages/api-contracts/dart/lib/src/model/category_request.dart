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
/// * [budgetGroup] - Grupo 50/30/20; obrigatório em categorias de despesa e ignorado nas de receita
/// * [color] 
/// * [icon] - Nome de um ícone do Material Symbols, como home ou restaurant
/// * [kind] - Tipo da categoria; sem ele, é de despesa. Não muda depois de criada
/// * [monthlyLimitCents] - Limite de gasto mensal em centavos, só em categoria de despesa. Na criação, ausente ou 0 deixa sem limite; na edição, ausente mantém o limite atual e 0 o remove
/// * [name] 
@BuiltValue()
abstract class CategoryRequest implements Built<CategoryRequest, CategoryRequestBuilder> {
  /// Grupo 50/30/20; obrigatório em categorias de despesa e ignorado nas de receita
  @BuiltValueField(wireName: r'budgetGroup')
  CategoryRequestBudgetGroupEnum? get budgetGroup;
  // enum budgetGroupEnum {  NEEDS,  WANTS,  SAVINGS,  UNCLASSIFIED,  };

  @BuiltValueField(wireName: r'color')
  String get color;

  /// Nome de um ícone do Material Symbols, como home ou restaurant
  @BuiltValueField(wireName: r'icon')
  String get icon;

  /// Tipo da categoria; sem ele, é de despesa. Não muda depois de criada
  @BuiltValueField(wireName: r'kind')
  CategoryRequestKindEnum? get kind;
  // enum kindEnum {  EXPENSE,  INCOME,  };

  /// Limite de gasto mensal em centavos, só em categoria de despesa. Na criação, ausente ou 0 deixa sem limite; na edição, ausente mantém o limite atual e 0 o remove
  @BuiltValueField(wireName: r'monthlyLimitCents')
  int? get monthlyLimitCents;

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
    if (object.budgetGroup != null) {
      yield r'budgetGroup';
      yield serializers.serialize(
        object.budgetGroup,
        specifiedType: const FullType(CategoryRequestBudgetGroupEnum),
      );
    }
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
    if (object.kind != null) {
      yield r'kind';
      yield serializers.serialize(
        object.kind,
        specifiedType: const FullType(CategoryRequestKindEnum),
      );
    }
    if (object.monthlyLimitCents != null) {
      yield r'monthlyLimitCents';
      yield serializers.serialize(
        object.monthlyLimitCents,
        specifiedType: const FullType(int),
      );
    }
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
            specifiedType: const FullType.nullable(CategoryRequestBudgetGroupEnum),
          ) as CategoryRequestBudgetGroupEnum?;
          if (valueDes == null) continue;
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
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(CategoryRequestKindEnum),
          ) as CategoryRequestKindEnum?;
          if (valueDes == null) continue;
          result.kind = valueDes;
          break;
        case r'monthlyLimitCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.monthlyLimitCents = valueDes;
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


/// Grupo 50/30/20; obrigatório em categorias de despesa e ignorado nas de receita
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

/// Tipo da categoria; sem ele, é de despesa. Não muda depois de criada
class CategoryRequestKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'EXPENSE')
  static const CategoryRequestKindEnum EXPENSE = _$categoryRequestKindEnum_EXPENSE;
  @BuiltValueEnumConst(wireName: r'INCOME')
  static const CategoryRequestKindEnum INCOME = _$categoryRequestKindEnum_INCOME;

  static Serializer<CategoryRequestKindEnum> get serializer => _$categoryRequestKindEnumSerializer;

  const CategoryRequestKindEnum._(String name): super(name);

  static BuiltSet<CategoryRequestKindEnum> get values => _$categoryRequestKindEnumValues;
  static CategoryRequestKindEnum valueOf(String name) => _$categoryRequestKindEnumValueOf(name);
}

