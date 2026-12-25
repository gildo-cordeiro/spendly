//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'schedule_card_total.g.dart';

/// ScheduleCardTotal
///
/// Properties:
/// * [cardId] 
/// * [endingCents] 
/// * [endingCount] 
/// * [pendingCents] 
/// * [totalCents] 
@BuiltValue()
abstract class ScheduleCardTotal implements Built<ScheduleCardTotal, ScheduleCardTotalBuilder> {
  @BuiltValueField(wireName: r'cardId')
  String? get cardId;

  @BuiltValueField(wireName: r'endingCents')
  int get endingCents;

  @BuiltValueField(wireName: r'endingCount')
  int get endingCount;

  @BuiltValueField(wireName: r'pendingCents')
  int get pendingCents;

  @BuiltValueField(wireName: r'totalCents')
  int get totalCents;

  ScheduleCardTotal._();

  factory ScheduleCardTotal([void updates(ScheduleCardTotalBuilder b)]) = _$ScheduleCardTotal;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ScheduleCardTotalBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ScheduleCardTotal> get serializer => _$ScheduleCardTotalSerializer();
}

class _$ScheduleCardTotalSerializer implements PrimitiveSerializer<ScheduleCardTotal> {
  @override
  final Iterable<Type> types = const [ScheduleCardTotal, _$ScheduleCardTotal];

  @override
  final String wireName = r'ScheduleCardTotal';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ScheduleCardTotal object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.cardId != null) {
      yield r'cardId';
      yield serializers.serialize(
        object.cardId,
        specifiedType: const FullType(String),
      );
    }
    yield r'endingCents';
    yield serializers.serialize(
      object.endingCents,
      specifiedType: const FullType(int),
    );
    yield r'endingCount';
    yield serializers.serialize(
      object.endingCount,
      specifiedType: const FullType(int),
    );
    yield r'pendingCents';
    yield serializers.serialize(
      object.pendingCents,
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
    ScheduleCardTotal object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ScheduleCardTotalBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'cardId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.cardId = valueDes;
          break;
        case r'endingCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.endingCents = valueDes;
          break;
        case r'endingCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.endingCount = valueDes;
          break;
        case r'pendingCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.pendingCents = valueDes;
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
  ScheduleCardTotal deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ScheduleCardTotalBuilder();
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


