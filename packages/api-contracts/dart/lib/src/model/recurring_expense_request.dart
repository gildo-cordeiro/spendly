//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'recurring_expense_request.g.dart';

/// RecurringExpenseRequest
///
/// Properties:
/// * [amountCents] - Valor mensal em centavos
/// * [categoryId] 
/// * [dayOfMonth] - Dia do mês do vencimento; em meses mais curtos vale o último dia
/// * [description] 
@BuiltValue()
abstract class RecurringExpenseRequest implements Built<RecurringExpenseRequest, RecurringExpenseRequestBuilder> {
  /// Valor mensal em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  @BuiltValueField(wireName: r'categoryId')
  String get categoryId;

  /// Dia do mês do vencimento; em meses mais curtos vale o último dia
  @BuiltValueField(wireName: r'dayOfMonth')
  int get dayOfMonth;

  @BuiltValueField(wireName: r'description')
  String get description;

  RecurringExpenseRequest._();

  factory RecurringExpenseRequest([void updates(RecurringExpenseRequestBuilder b)]) = _$RecurringExpenseRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RecurringExpenseRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RecurringExpenseRequest> get serializer => _$RecurringExpenseRequestSerializer();
}

class _$RecurringExpenseRequestSerializer implements PrimitiveSerializer<RecurringExpenseRequest> {
  @override
  final Iterable<Type> types = const [RecurringExpenseRequest, _$RecurringExpenseRequest];

  @override
  final String wireName = r'RecurringExpenseRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RecurringExpenseRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
    yield r'categoryId';
    yield serializers.serialize(
      object.categoryId,
      specifiedType: const FullType(String),
    );
    yield r'dayOfMonth';
    yield serializers.serialize(
      object.dayOfMonth,
      specifiedType: const FullType(int),
    );
    yield r'description';
    yield serializers.serialize(
      object.description,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RecurringExpenseRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RecurringExpenseRequestBuilder result,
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
        case r'categoryId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.categoryId = valueDes;
          break;
        case r'dayOfMonth':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.dayOfMonth = valueDes;
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.description = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RecurringExpenseRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RecurringExpenseRequestBuilder();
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


