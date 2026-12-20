//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/mascot_preference_request.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'preferences_request.g.dart';

/// Altera só os campos enviados; ao menos um é obrigatório
///
/// Properties:
/// * [incomeTrackingEnabled] 
/// * [mascot] 
@BuiltValue()
abstract class PreferencesRequest implements Built<PreferencesRequest, PreferencesRequestBuilder> {
  @BuiltValueField(wireName: r'incomeTrackingEnabled')
  bool? get incomeTrackingEnabled;

  @BuiltValueField(wireName: r'mascot')
  MascotPreferenceRequest? get mascot;

  PreferencesRequest._();

  factory PreferencesRequest([void updates(PreferencesRequestBuilder b)]) = _$PreferencesRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PreferencesRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PreferencesRequest> get serializer => _$PreferencesRequestSerializer();
}

class _$PreferencesRequestSerializer implements PrimitiveSerializer<PreferencesRequest> {
  @override
  final Iterable<Type> types = const [PreferencesRequest, _$PreferencesRequest];

  @override
  final String wireName = r'PreferencesRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PreferencesRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.incomeTrackingEnabled != null) {
      yield r'incomeTrackingEnabled';
      yield serializers.serialize(
        object.incomeTrackingEnabled,
        specifiedType: const FullType(bool),
      );
    }
    if (object.mascot != null) {
      yield r'mascot';
      yield serializers.serialize(
        object.mascot,
        specifiedType: const FullType(MascotPreferenceRequest),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PreferencesRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PreferencesRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'incomeTrackingEnabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.incomeTrackingEnabled = valueDes;
          break;
        case r'mascot':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MascotPreferenceRequest),
          ) as MascotPreferenceRequest?;
          if (valueDes == null) continue;
          result.mascot.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PreferencesRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PreferencesRequestBuilder();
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


