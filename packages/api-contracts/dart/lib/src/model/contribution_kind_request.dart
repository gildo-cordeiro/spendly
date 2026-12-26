//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'contribution_kind_request.g.dart';

/// ContributionKindRequest
///
/// Properties:
/// * [kind] - DEPOSIT ou YIELD; retirada não muda de tipo
@BuiltValue()
abstract class ContributionKindRequest implements Built<ContributionKindRequest, ContributionKindRequestBuilder> {
  /// DEPOSIT ou YIELD; retirada não muda de tipo
  @BuiltValueField(wireName: r'kind')
  ContributionKindRequestKindEnum get kind;
  // enum kindEnum {  DEPOSIT,  WITHDRAWAL,  YIELD,  };

  ContributionKindRequest._();

  factory ContributionKindRequest([void updates(ContributionKindRequestBuilder b)]) = _$ContributionKindRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ContributionKindRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ContributionKindRequest> get serializer => _$ContributionKindRequestSerializer();
}

class _$ContributionKindRequestSerializer implements PrimitiveSerializer<ContributionKindRequest> {
  @override
  final Iterable<Type> types = const [ContributionKindRequest, _$ContributionKindRequest];

  @override
  final String wireName = r'ContributionKindRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ContributionKindRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(ContributionKindRequestKindEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ContributionKindRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ContributionKindRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ContributionKindRequestKindEnum),
          ) as ContributionKindRequestKindEnum;
          result.kind = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ContributionKindRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ContributionKindRequestBuilder();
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


/// DEPOSIT ou YIELD; retirada não muda de tipo
class ContributionKindRequestKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'DEPOSIT')
  static const ContributionKindRequestKindEnum DEPOSIT = _$contributionKindRequestKindEnum_DEPOSIT;
  @BuiltValueEnumConst(wireName: r'WITHDRAWAL')
  static const ContributionKindRequestKindEnum WITHDRAWAL = _$contributionKindRequestKindEnum_WITHDRAWAL;
  @BuiltValueEnumConst(wireName: r'YIELD')
  static const ContributionKindRequestKindEnum YIELD = _$contributionKindRequestKindEnum_YIELD;

  static Serializer<ContributionKindRequestKindEnum> get serializer => _$contributionKindRequestKindEnumSerializer;

  const ContributionKindRequestKindEnum._(String name): super(name);

  static BuiltSet<ContributionKindRequestKindEnum> get values => _$contributionKindRequestKindEnumValues;
  static ContributionKindRequestKindEnum valueOf(String name) => _$contributionKindRequestKindEnumValueOf(name);
}

