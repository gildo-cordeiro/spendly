//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'category_limit.g.dart';

/// CategoryLimit
///
/// Properties:
/// * [limitCents] - Limite mensal em centavos
/// * [remainingCents] - Limite menos gasto em centavos; negativo quando estourou
/// * [status] - ON_TRACK até 80% usado, NEAR_LIMIT de 80% a 100%, EXCEEDED acima do limite
/// * [usedBasisPoints] - Parte do limite usada em pontos-base (10000 = 100%)
@BuiltValue()
abstract class CategoryLimit implements Built<CategoryLimit, CategoryLimitBuilder> {
  /// Limite mensal em centavos
  @BuiltValueField(wireName: r'limitCents')
  int get limitCents;

  /// Limite menos gasto em centavos; negativo quando estourou
  @BuiltValueField(wireName: r'remainingCents')
  int get remainingCents;

  /// ON_TRACK até 80% usado, NEAR_LIMIT de 80% a 100%, EXCEEDED acima do limite
  @BuiltValueField(wireName: r'status')
  CategoryLimitStatusEnum get status;
  // enum statusEnum {  ON_TRACK,  NEAR_LIMIT,  EXCEEDED,  };

  /// Parte do limite usada em pontos-base (10000 = 100%)
  @BuiltValueField(wireName: r'usedBasisPoints')
  int get usedBasisPoints;

  CategoryLimit._();

  factory CategoryLimit([void updates(CategoryLimitBuilder b)]) = _$CategoryLimit;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CategoryLimitBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CategoryLimit> get serializer => _$CategoryLimitSerializer();
}

class _$CategoryLimitSerializer implements PrimitiveSerializer<CategoryLimit> {
  @override
  final Iterable<Type> types = const [CategoryLimit, _$CategoryLimit];

  @override
  final String wireName = r'CategoryLimit';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CategoryLimit object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'limitCents';
    yield serializers.serialize(
      object.limitCents,
      specifiedType: const FullType(int),
    );
    yield r'remainingCents';
    yield serializers.serialize(
      object.remainingCents,
      specifiedType: const FullType(int),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(CategoryLimitStatusEnum),
    );
    yield r'usedBasisPoints';
    yield serializers.serialize(
      object.usedBasisPoints,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CategoryLimit object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CategoryLimitBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'limitCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.limitCents = valueDes;
          break;
        case r'remainingCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.remainingCents = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CategoryLimitStatusEnum),
          ) as CategoryLimitStatusEnum;
          result.status = valueDes;
          break;
        case r'usedBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.usedBasisPoints = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CategoryLimit deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CategoryLimitBuilder();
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


/// ON_TRACK até 80% usado, NEAR_LIMIT de 80% a 100%, EXCEEDED acima do limite
class CategoryLimitStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ON_TRACK')
  static const CategoryLimitStatusEnum ON_TRACK = _$categoryLimitStatusEnum_ON_TRACK;
  @BuiltValueEnumConst(wireName: r'NEAR_LIMIT')
  static const CategoryLimitStatusEnum NEAR_LIMIT = _$categoryLimitStatusEnum_NEAR_LIMIT;
  @BuiltValueEnumConst(wireName: r'EXCEEDED')
  static const CategoryLimitStatusEnum EXCEEDED = _$categoryLimitStatusEnum_EXCEEDED;

  static Serializer<CategoryLimitStatusEnum> get serializer => _$categoryLimitStatusEnumSerializer;

  const CategoryLimitStatusEnum._(String name): super(name);

  static BuiltSet<CategoryLimitStatusEnum> get values => _$categoryLimitStatusEnumValues;
  static CategoryLimitStatusEnum valueOf(String name) => _$categoryLimitStatusEnumValueOf(name);
}

