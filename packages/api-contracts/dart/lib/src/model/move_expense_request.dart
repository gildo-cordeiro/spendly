//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'move_expense_request.g.dart';

/// MoveExpenseRequest
///
/// Properties:
/// * [cardId] - Cartão do perfil de destino. Ausente: usa o de mesmo nome no destino; sem correspondente, a despesa fica sem cartão e as parcelas passam a vencer na data da compra.
/// * [categoryId] - Categoria de despesa do perfil de destino. Ausente: usa a de mesmo nome no destino e, se não houver, cria uma igual (nome, cor, ícone e grupo 50/30/20).
/// * [targetProfile] - Perfil de destino; precisa ser diferente do perfil ativo
@BuiltValue()
abstract class MoveExpenseRequest implements Built<MoveExpenseRequest, MoveExpenseRequestBuilder> {
  /// Cartão do perfil de destino. Ausente: usa o de mesmo nome no destino; sem correspondente, a despesa fica sem cartão e as parcelas passam a vencer na data da compra.
  @BuiltValueField(wireName: r'cardId')
  String? get cardId;

  /// Categoria de despesa do perfil de destino. Ausente: usa a de mesmo nome no destino e, se não houver, cria uma igual (nome, cor, ícone e grupo 50/30/20).
  @BuiltValueField(wireName: r'categoryId')
  String? get categoryId;

  /// Perfil de destino; precisa ser diferente do perfil ativo
  @BuiltValueField(wireName: r'targetProfile')
  MoveExpenseRequestTargetProfileEnum get targetProfile;
  // enum targetProfileEnum {  PERSONAL,  COUPLE,  };

  MoveExpenseRequest._();

  factory MoveExpenseRequest([void updates(MoveExpenseRequestBuilder b)]) = _$MoveExpenseRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MoveExpenseRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MoveExpenseRequest> get serializer => _$MoveExpenseRequestSerializer();
}

class _$MoveExpenseRequestSerializer implements PrimitiveSerializer<MoveExpenseRequest> {
  @override
  final Iterable<Type> types = const [MoveExpenseRequest, _$MoveExpenseRequest];

  @override
  final String wireName = r'MoveExpenseRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MoveExpenseRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.cardId != null) {
      yield r'cardId';
      yield serializers.serialize(
        object.cardId,
        specifiedType: const FullType(String),
      );
    }
    if (object.categoryId != null) {
      yield r'categoryId';
      yield serializers.serialize(
        object.categoryId,
        specifiedType: const FullType(String),
      );
    }
    yield r'targetProfile';
    yield serializers.serialize(
      object.targetProfile,
      specifiedType: const FullType(MoveExpenseRequestTargetProfileEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MoveExpenseRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MoveExpenseRequestBuilder result,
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
        case r'categoryId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.categoryId = valueDes;
          break;
        case r'targetProfile':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MoveExpenseRequestTargetProfileEnum),
          ) as MoveExpenseRequestTargetProfileEnum;
          result.targetProfile = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MoveExpenseRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MoveExpenseRequestBuilder();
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


/// Perfil de destino; precisa ser diferente do perfil ativo
class MoveExpenseRequestTargetProfileEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PERSONAL')
  static const MoveExpenseRequestTargetProfileEnum PERSONAL = _$moveExpenseRequestTargetProfileEnum_PERSONAL;
  @BuiltValueEnumConst(wireName: r'COUPLE')
  static const MoveExpenseRequestTargetProfileEnum COUPLE = _$moveExpenseRequestTargetProfileEnum_COUPLE;

  static Serializer<MoveExpenseRequestTargetProfileEnum> get serializer => _$moveExpenseRequestTargetProfileEnumSerializer;

  const MoveExpenseRequestTargetProfileEnum._(String name): super(name);

  static BuiltSet<MoveExpenseRequestTargetProfileEnum> get values => _$moveExpenseRequestTargetProfileEnumValues;
  static MoveExpenseRequestTargetProfileEnum valueOf(String name) => _$moveExpenseRequestTargetProfileEnumValueOf(name);
}

