//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'contribution_request.g.dart';

/// ContributionRequest
///
/// Properties:
/// * [amountCents] - Valor do aporte em centavos
/// * [date] - Data do aporte
@BuiltValue()
abstract class ContributionRequest implements Built<ContributionRequest, ContributionRequestBuilder> {
  /// Valor do aporte em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  /// Data do aporte
  @BuiltValueField(wireName: r'date')
  Date get date;

  ContributionRequest._();

  factory ContributionRequest([void updates(ContributionRequestBuilder b)]) = _$ContributionRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ContributionRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ContributionRequest> get serializer => _$ContributionRequestSerializer();
}

class _$ContributionRequestSerializer implements PrimitiveSerializer<ContributionRequest> {
  @override
  final Iterable<Type> types = const [ContributionRequest, _$ContributionRequest];

  @override
  final String wireName = r'ContributionRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ContributionRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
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
    ContributionRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ContributionRequestBuilder result,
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
  ContributionRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ContributionRequestBuilder();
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


