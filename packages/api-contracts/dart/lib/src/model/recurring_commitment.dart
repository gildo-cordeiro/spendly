//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:spendly_api/src/model/category.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'recurring_commitment.g.dart';

/// RecurringCommitment
///
/// Properties:
/// * [amountCents] - Valor previsto, em centavos
/// * [category] 
/// * [description] 
/// * [dueDate] 
/// * [id] 
@BuiltValue()
abstract class RecurringCommitment implements Built<RecurringCommitment, RecurringCommitmentBuilder> {
  /// Valor previsto, em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  @BuiltValueField(wireName: r'category')
  Category get category;

  @BuiltValueField(wireName: r'description')
  String get description;

  @BuiltValueField(wireName: r'dueDate')
  Date get dueDate;

  @BuiltValueField(wireName: r'id')
  String get id;

  RecurringCommitment._();

  factory RecurringCommitment([void updates(RecurringCommitmentBuilder b)]) = _$RecurringCommitment;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RecurringCommitmentBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RecurringCommitment> get serializer => _$RecurringCommitmentSerializer();
}

class _$RecurringCommitmentSerializer implements PrimitiveSerializer<RecurringCommitment> {
  @override
  final Iterable<Type> types = const [RecurringCommitment, _$RecurringCommitment];

  @override
  final String wireName = r'RecurringCommitment';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RecurringCommitment object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
    yield r'category';
    yield serializers.serialize(
      object.category,
      specifiedType: const FullType(Category),
    );
    yield r'description';
    yield serializers.serialize(
      object.description,
      specifiedType: const FullType(String),
    );
    yield r'dueDate';
    yield serializers.serialize(
      object.dueDate,
      specifiedType: const FullType(Date),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RecurringCommitment object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RecurringCommitmentBuilder result,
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
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Category),
          ) as Category;
          result.category.replace(valueDes);
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.description = valueDes;
          break;
        case r'dueDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.dueDate = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RecurringCommitment deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RecurringCommitmentBuilder();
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


