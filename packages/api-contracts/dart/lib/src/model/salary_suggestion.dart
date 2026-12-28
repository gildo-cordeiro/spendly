//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'salary_suggestion.g.dart';

/// Receita fixa da categoria Salário que pode virar dia de salário
///
/// Properties:
/// * [amountCents] - Valor em centavos
/// * [day] 
/// * [description] 
/// * [used] - Se o dia já está entre os dias de salário
@BuiltValue()
abstract class SalarySuggestion implements Built<SalarySuggestion, SalarySuggestionBuilder> {
  /// Valor em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  @BuiltValueField(wireName: r'day')
  int get day;

  @BuiltValueField(wireName: r'description')
  String get description;

  /// Se o dia já está entre os dias de salário
  @BuiltValueField(wireName: r'used')
  bool get used;

  SalarySuggestion._();

  factory SalarySuggestion([void updates(SalarySuggestionBuilder b)]) = _$SalarySuggestion;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SalarySuggestionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SalarySuggestion> get serializer => _$SalarySuggestionSerializer();
}

class _$SalarySuggestionSerializer implements PrimitiveSerializer<SalarySuggestion> {
  @override
  final Iterable<Type> types = const [SalarySuggestion, _$SalarySuggestion];

  @override
  final String wireName = r'SalarySuggestion';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SalarySuggestion object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
    yield r'day';
    yield serializers.serialize(
      object.day,
      specifiedType: const FullType(int),
    );
    yield r'description';
    yield serializers.serialize(
      object.description,
      specifiedType: const FullType(String),
    );
    yield r'used';
    yield serializers.serialize(
      object.used,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SalarySuggestion object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SalarySuggestionBuilder result,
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
        case r'day':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.day = valueDes;
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.description = valueDes;
          break;
        case r'used':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.used = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SalarySuggestion deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SalarySuggestionBuilder();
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


