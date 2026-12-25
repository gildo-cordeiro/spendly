//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/category_change.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'category_comparison.g.dart';

/// CategoryComparison
///
/// Properties:
/// * [biggestDecrease] - Maior queda em reais entre categorias que já tinham gasto no mês anterior
/// * [biggestIncrease] - Maior alta em reais entre categorias que já tinham gasto no mês anterior
/// * [changeBasisPoints] - Variação do total em pontos-base; ausente sem gasto no mês anterior
/// * [differenceCents] 
/// * [items] - Categorias com gasto em algum dos dois meses, pela maior diferença absoluta
/// * [month] 
/// * [previousMonth] 
/// * [previousTotalCents] 
/// * [totalCents] 
@BuiltValue()
abstract class CategoryComparison implements Built<CategoryComparison, CategoryComparisonBuilder> {
  /// Maior queda em reais entre categorias que já tinham gasto no mês anterior
  @BuiltValueField(wireName: r'biggestDecrease')
  CategoryChange? get biggestDecrease;

  /// Maior alta em reais entre categorias que já tinham gasto no mês anterior
  @BuiltValueField(wireName: r'biggestIncrease')
  CategoryChange? get biggestIncrease;

  /// Variação do total em pontos-base; ausente sem gasto no mês anterior
  @BuiltValueField(wireName: r'changeBasisPoints')
  int? get changeBasisPoints;

  @BuiltValueField(wireName: r'differenceCents')
  int get differenceCents;

  /// Categorias com gasto em algum dos dois meses, pela maior diferença absoluta
  @BuiltValueField(wireName: r'items')
  BuiltList<CategoryChange> get items;

  @BuiltValueField(wireName: r'month')
  String get month;

  @BuiltValueField(wireName: r'previousMonth')
  String get previousMonth;

  @BuiltValueField(wireName: r'previousTotalCents')
  int get previousTotalCents;

  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  CategoryComparison._();

  factory CategoryComparison([void updates(CategoryComparisonBuilder b)]) = _$CategoryComparison;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CategoryComparisonBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CategoryComparison> get serializer => _$CategoryComparisonSerializer();
}

class _$CategoryComparisonSerializer implements PrimitiveSerializer<CategoryComparison> {
  @override
  final Iterable<Type> types = const [CategoryComparison, _$CategoryComparison];

  @override
  final String wireName = r'CategoryComparison';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CategoryComparison object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.biggestDecrease != null) {
      yield r'biggestDecrease';
      yield serializers.serialize(
        object.biggestDecrease,
        specifiedType: const FullType(CategoryChange),
      );
    }
    if (object.biggestIncrease != null) {
      yield r'biggestIncrease';
      yield serializers.serialize(
        object.biggestIncrease,
        specifiedType: const FullType(CategoryChange),
      );
    }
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
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(CategoryChange)]),
    );
    yield r'month';
    yield serializers.serialize(
      object.month,
      specifiedType: const FullType(String),
    );
    yield r'previousMonth';
    yield serializers.serialize(
      object.previousMonth,
      specifiedType: const FullType(String),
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
  }

  @override
  Object serialize(
    Serializers serializers,
    CategoryComparison object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CategoryComparisonBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'biggestDecrease':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(CategoryChange),
          ) as CategoryChange?;
          if (valueDes == null) continue;
          result.biggestDecrease.replace(valueDes);
          break;
        case r'biggestIncrease':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(CategoryChange),
          ) as CategoryChange?;
          if (valueDes == null) continue;
          result.biggestIncrease.replace(valueDes);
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
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CategoryChange)]),
          ) as BuiltList<CategoryChange>;
          result.items.replace(valueDes);
          break;
        case r'month':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.month = valueDes;
          break;
        case r'previousMonth':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.previousMonth = valueDes;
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CategoryComparison deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CategoryComparisonBuilder();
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


