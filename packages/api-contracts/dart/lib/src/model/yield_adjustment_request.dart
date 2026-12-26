//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'yield_adjustment_request.g.dart';

/// YieldAdjustmentRequest
///
/// Properties:
/// * [balanceCents] - Saldo atual da caixinha no banco, em centavos
/// * [date] - Data do ajuste
@BuiltValue()
abstract class YieldAdjustmentRequest implements Built<YieldAdjustmentRequest, YieldAdjustmentRequestBuilder> {
  /// Saldo atual da caixinha no banco, em centavos
  @BuiltValueField(wireName: r'balanceCents')
  int get balanceCents;

  /// Data do ajuste
  @BuiltValueField(wireName: r'date')
  Date get date;

  YieldAdjustmentRequest._();

  factory YieldAdjustmentRequest([void updates(YieldAdjustmentRequestBuilder b)]) = _$YieldAdjustmentRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(YieldAdjustmentRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<YieldAdjustmentRequest> get serializer => _$YieldAdjustmentRequestSerializer();
}

class _$YieldAdjustmentRequestSerializer implements PrimitiveSerializer<YieldAdjustmentRequest> {
  @override
  final Iterable<Type> types = const [YieldAdjustmentRequest, _$YieldAdjustmentRequest];

  @override
  final String wireName = r'YieldAdjustmentRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    YieldAdjustmentRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'balanceCents';
    yield serializers.serialize(
      object.balanceCents,
      specifiedType: const FullType(int),
    );
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(Date),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    YieldAdjustmentRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required YieldAdjustmentRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'balanceCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.balanceCents = valueDes;
          break;
        case r'date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.date = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  YieldAdjustmentRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = YieldAdjustmentRequestBuilder();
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


