//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'budget_request.g.dart';

/// BudgetRequest
///
/// Properties:
/// * [amountCents] - Orçamento do mês em centavos
@BuiltValue()
abstract class BudgetRequest implements Built<BudgetRequest, BudgetRequestBuilder> {
  /// Orçamento do mês em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  BudgetRequest._();

  factory BudgetRequest([void updates(BudgetRequestBuilder b)]) = _$BudgetRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BudgetRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BudgetRequest> get serializer => _$BudgetRequestSerializer();
}

class _$BudgetRequestSerializer implements PrimitiveSerializer<BudgetRequest> {
  @override
  final Iterable<Type> types = const [BudgetRequest, _$BudgetRequest];

  @override
  final String wireName = r'BudgetRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BudgetRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BudgetRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BudgetRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'amountCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountCents = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BudgetRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BudgetRequestBuilder();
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


