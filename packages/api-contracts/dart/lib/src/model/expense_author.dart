//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'expense_author.g.dart';

/// Quem registrou a despesa
///
/// Properties:
/// * [id] 
/// * [name] 
@BuiltValue()
abstract class ExpenseAuthor implements Built<ExpenseAuthor, ExpenseAuthorBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'name')
  String get name;

  ExpenseAuthor._();

  factory ExpenseAuthor([void updates(ExpenseAuthorBuilder b)]) = _$ExpenseAuthor;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ExpenseAuthorBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ExpenseAuthor> get serializer => _$ExpenseAuthorSerializer();
}

class _$ExpenseAuthorSerializer implements PrimitiveSerializer<ExpenseAuthor> {
  @override
  final Iterable<Type> types = const [ExpenseAuthor, _$ExpenseAuthor];

  @override
  final String wireName = r'ExpenseAuthor';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ExpenseAuthor object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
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
    ExpenseAuthor object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ExpenseAuthorBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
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
  ExpenseAuthor deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ExpenseAuthorBuilder();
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


