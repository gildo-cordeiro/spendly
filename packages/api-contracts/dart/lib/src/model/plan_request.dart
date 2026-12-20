//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'plan_request.g.dart';

/// PlanRequest
///
/// Properties:
/// * [incomeCents] - Renda do mês em centavos
/// * [needsBasisPoints] - Necessidades em pontos-base (10000 = 100%); sem os três percentuais vale 50/30/20
/// * [savingsBasisPoints] - Poupança em pontos-base (10000 = 100%)
/// * [wantsBasisPoints] - Desejos em pontos-base (10000 = 100%)
@BuiltValue()
abstract class PlanRequest implements Built<PlanRequest, PlanRequestBuilder> {
  /// Renda do mês em centavos
  @BuiltValueField(wireName: r'incomeCents')
  int get incomeCents;

  /// Necessidades em pontos-base (10000 = 100%); sem os três percentuais vale 50/30/20
  @BuiltValueField(wireName: r'needsBasisPoints')
  int? get needsBasisPoints;

  /// Poupança em pontos-base (10000 = 100%)
  @BuiltValueField(wireName: r'savingsBasisPoints')
  int? get savingsBasisPoints;

  /// Desejos em pontos-base (10000 = 100%)
  @BuiltValueField(wireName: r'wantsBasisPoints')
  int? get wantsBasisPoints;

  PlanRequest._();

  factory PlanRequest([void updates(PlanRequestBuilder b)]) = _$PlanRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlanRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PlanRequest> get serializer => _$PlanRequestSerializer();
}

class _$PlanRequestSerializer implements PrimitiveSerializer<PlanRequest> {
  @override
  final Iterable<Type> types = const [PlanRequest, _$PlanRequest];

  @override
  final String wireName = r'PlanRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PlanRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'incomeCents';
    yield serializers.serialize(
      object.incomeCents,
      specifiedType: const FullType(int),
    );
    if (object.needsBasisPoints != null) {
      yield r'needsBasisPoints';
      yield serializers.serialize(
        object.needsBasisPoints,
        specifiedType: const FullType(int),
      );
    }
    if (object.savingsBasisPoints != null) {
      yield r'savingsBasisPoints';
      yield serializers.serialize(
        object.savingsBasisPoints,
        specifiedType: const FullType(int),
      );
    }
    if (object.wantsBasisPoints != null) {
      yield r'wantsBasisPoints';
      yield serializers.serialize(
        object.wantsBasisPoints,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PlanRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PlanRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'incomeCents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.incomeCents = valueDes;
          break;
        case r'needsBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.needsBasisPoints = valueDes;
          break;
        case r'savingsBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.savingsBasisPoints = valueDes;
          break;
        case r'wantsBasisPoints':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.wantsBasisPoints = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PlanRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlanRequestBuilder();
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


