//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/settlement_split_request.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'settlement_settings_request.g.dart';

/// SettlementSettingsRequest
///
/// Properties:
/// * [enabled] - Liga ou desliga o acerto de contas do casal; desligar não apaga nada
/// * [split] - Nova regra de divisão; ausente mantém as regras atuais
@BuiltValue()
abstract class SettlementSettingsRequest implements Built<SettlementSettingsRequest, SettlementSettingsRequestBuilder> {
  /// Liga ou desliga o acerto de contas do casal; desligar não apaga nada
  @BuiltValueField(wireName: r'enabled')
  bool get enabled;

  /// Nova regra de divisão; ausente mantém as regras atuais
  @BuiltValueField(wireName: r'split')
  SettlementSplitRequest? get split;

  SettlementSettingsRequest._();

  factory SettlementSettingsRequest([void updates(SettlementSettingsRequestBuilder b)]) = _$SettlementSettingsRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SettlementSettingsRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SettlementSettingsRequest> get serializer => _$SettlementSettingsRequestSerializer();
}

class _$SettlementSettingsRequestSerializer implements PrimitiveSerializer<SettlementSettingsRequest> {
  @override
  final Iterable<Type> types = const [SettlementSettingsRequest, _$SettlementSettingsRequest];

  @override
  final String wireName = r'SettlementSettingsRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SettlementSettingsRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'enabled';
    yield serializers.serialize(
      object.enabled,
      specifiedType: const FullType(bool),
    );
    if (object.split != null) {
      yield r'split';
      yield serializers.serialize(
        object.split,
        specifiedType: const FullType(SettlementSplitRequest),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SettlementSettingsRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SettlementSettingsRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.enabled = valueDes;
          break;
        case r'split':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(SettlementSplitRequest),
          ) as SettlementSplitRequest?;
          if (valueDes == null) continue;
          result.split.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SettlementSettingsRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SettlementSettingsRequestBuilder();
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


