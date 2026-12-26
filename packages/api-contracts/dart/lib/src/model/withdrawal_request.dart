//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'withdrawal_request.g.dart';

/// WithdrawalRequest
///
/// Properties:
/// * [amountCents] - Valor da retirada em centavos
/// * [date] - Data da retirada
/// * [note] - Motivo opcional
@BuiltValue()
abstract class WithdrawalRequest implements Built<WithdrawalRequest, WithdrawalRequestBuilder> {
  /// Valor da retirada em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  /// Data da retirada
  @BuiltValueField(wireName: r'date')
  Date get date;

  /// Motivo opcional
  @BuiltValueField(wireName: r'note')
  String? get note;

  WithdrawalRequest._();

  factory WithdrawalRequest([void updates(WithdrawalRequestBuilder b)]) = _$WithdrawalRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WithdrawalRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<WithdrawalRequest> get serializer => _$WithdrawalRequestSerializer();
}

class _$WithdrawalRequestSerializer implements PrimitiveSerializer<WithdrawalRequest> {
  @override
  final Iterable<Type> types = const [WithdrawalRequest, _$WithdrawalRequest];

  @override
  final String wireName = r'WithdrawalRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WithdrawalRequest object, {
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
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    WithdrawalRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WithdrawalRequestBuilder result,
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
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  WithdrawalRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WithdrawalRequestBuilder();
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


