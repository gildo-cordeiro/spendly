//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'start_account_balance_request.g.dart';

/// StartAccountBalanceRequest
///
/// Properties:
/// * [balanceCents] - Saldo da conta hoje, em centavos
/// * [receivedIncomeIds] - Receitas com data futura que já caíram e portanto já estão no saldo informado
@BuiltValue()
abstract class StartAccountBalanceRequest implements Built<StartAccountBalanceRequest, StartAccountBalanceRequestBuilder> {
  /// Saldo da conta hoje, em centavos
  @BuiltValueField(wireName: r'balanceCents')
  int get balanceCents;

  /// Receitas com data futura que já caíram e portanto já estão no saldo informado
  @BuiltValueField(wireName: r'receivedIncomeIds')
  BuiltSet<String>? get receivedIncomeIds;

  StartAccountBalanceRequest._();

  factory StartAccountBalanceRequest([void updates(StartAccountBalanceRequestBuilder b)]) = _$StartAccountBalanceRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StartAccountBalanceRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StartAccountBalanceRequest> get serializer => _$StartAccountBalanceRequestSerializer();
}

class _$StartAccountBalanceRequestSerializer implements PrimitiveSerializer<StartAccountBalanceRequest> {
  @override
  final Iterable<Type> types = const [StartAccountBalanceRequest, _$StartAccountBalanceRequest];

  @override
  final String wireName = r'StartAccountBalanceRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StartAccountBalanceRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'balanceCents';
    yield serializers.serialize(
      object.balanceCents,
      specifiedType: const FullType(int),
    );
    if (object.receivedIncomeIds != null) {
      yield r'receivedIncomeIds';
      yield serializers.serialize(
        object.receivedIncomeIds,
        specifiedType: const FullType(BuiltSet, [FullType(String)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    StartAccountBalanceRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StartAccountBalanceRequestBuilder result,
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
        case r'receivedIncomeIds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltSet, [FullType(String)]),
          ) as BuiltSet<String>?;
          if (valueDes == null) continue;
          result.receivedIncomeIds.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StartAccountBalanceRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StartAccountBalanceRequestBuilder();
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


