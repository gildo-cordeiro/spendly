//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'income_request.g.dart';

/// IncomeRequest
///
/// Properties:
/// * [amountCents] - Valor da receita em centavos
/// * [categoryId] - Categoria de receita ativa do mesmo perfil
/// * [date] - Data em que a receita entrou
/// * [description] 
/// * [recurring] - Receita fixa, que se repete todo mês; sem o campo, a alteração mantém o que já existe
/// * [recurringScope] - Só na alteração de uma receita fixa (com recurring verdadeiro): THIS muda apenas este lançamento; THIS_AND_FOLLOWING muda este, a fixa (meses ainda não abertos) e os lançamentos seguintes já gerados. Meses anteriores nunca mudam. Ausente equivale a THIS_AND_FOLLOWING.
/// * [recurringUntil] - Só com recurring verdadeiro: mês (AAAA-MM) do último lançamento da receita fixa; depois dele a fixa não gera mais lançamentos. Ausente: sem fim. Na alteração com THIS_AND_FOLLOWING, ausente remove o limite. Não pode ser anterior ao mês da data (VALIDATION_FAILED).
/// * [referenceMonth] - Mês do orçamento a que a receita pertence; sem ele, vale o mês da data
@BuiltValue()
abstract class IncomeRequest implements Built<IncomeRequest, IncomeRequestBuilder> {
  /// Valor da receita em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  /// Categoria de receita ativa do mesmo perfil
  @BuiltValueField(wireName: r'categoryId')
  String? get categoryId;

  /// Data em que a receita entrou
  @BuiltValueField(wireName: r'date')
  Date get date;

  @BuiltValueField(wireName: r'description')
  String get description;

  /// Receita fixa, que se repete todo mês; sem o campo, a alteração mantém o que já existe
  @BuiltValueField(wireName: r'recurring')
  bool? get recurring;

  /// Só na alteração de uma receita fixa (com recurring verdadeiro): THIS muda apenas este lançamento; THIS_AND_FOLLOWING muda este, a fixa (meses ainda não abertos) e os lançamentos seguintes já gerados. Meses anteriores nunca mudam. Ausente equivale a THIS_AND_FOLLOWING.
  @BuiltValueField(wireName: r'recurringScope')
  IncomeRequestRecurringScopeEnum? get recurringScope;
  // enum recurringScopeEnum {  THIS,  THIS_AND_FOLLOWING,  };

  /// Só com recurring verdadeiro: mês (AAAA-MM) do último lançamento da receita fixa; depois dele a fixa não gera mais lançamentos. Ausente: sem fim. Na alteração com THIS_AND_FOLLOWING, ausente remove o limite. Não pode ser anterior ao mês da data (VALIDATION_FAILED).
  @BuiltValueField(wireName: r'recurringUntil')
  String? get recurringUntil;

  /// Mês do orçamento a que a receita pertence; sem ele, vale o mês da data
  @BuiltValueField(wireName: r'referenceMonth')
  String? get referenceMonth;

  IncomeRequest._();

  factory IncomeRequest([void updates(IncomeRequestBuilder b)]) = _$IncomeRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IncomeRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<IncomeRequest> get serializer => _$IncomeRequestSerializer();
}

class _$IncomeRequestSerializer implements PrimitiveSerializer<IncomeRequest> {
  @override
  final Iterable<Type> types = const [IncomeRequest, _$IncomeRequest];

  @override
  final String wireName = r'IncomeRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IncomeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
    if (object.categoryId != null) {
      yield r'categoryId';
      yield serializers.serialize(
        object.categoryId,
        specifiedType: const FullType(String),
      );
    }
    yield r'date';
    yield serializers.serialize(
      object.date,
      specifiedType: const FullType(Date),
    );
    yield r'description';
    yield serializers.serialize(
      object.description,
      specifiedType: const FullType(String),
    );
    if (object.recurring != null) {
      yield r'recurring';
      yield serializers.serialize(
        object.recurring,
        specifiedType: const FullType(bool),
      );
    }
    if (object.recurringScope != null) {
      yield r'recurringScope';
      yield serializers.serialize(
        object.recurringScope,
        specifiedType: const FullType(IncomeRequestRecurringScopeEnum),
      );
    }
    if (object.recurringUntil != null) {
      yield r'recurringUntil';
      yield serializers.serialize(
        object.recurringUntil,
        specifiedType: const FullType(String),
      );
    }
    if (object.referenceMonth != null) {
      yield r'referenceMonth';
      yield serializers.serialize(
        object.referenceMonth,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    IncomeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required IncomeRequestBuilder result,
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
        case r'categoryId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.categoryId = valueDes;
          break;
        case r'date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.date = valueDes;
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.description = valueDes;
          break;
        case r'recurring':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.recurring = valueDes;
          break;
        case r'recurringScope':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(IncomeRequestRecurringScopeEnum),
          ) as IncomeRequestRecurringScopeEnum?;
          if (valueDes == null) continue;
          result.recurringScope = valueDes;
          break;
        case r'recurringUntil':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.recurringUntil = valueDes;
          break;
        case r'referenceMonth':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.referenceMonth = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  IncomeRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IncomeRequestBuilder();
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


/// Só na alteração de uma receita fixa (com recurring verdadeiro): THIS muda apenas este lançamento; THIS_AND_FOLLOWING muda este, a fixa (meses ainda não abertos) e os lançamentos seguintes já gerados. Meses anteriores nunca mudam. Ausente equivale a THIS_AND_FOLLOWING.
class IncomeRequestRecurringScopeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'THIS')
  static const IncomeRequestRecurringScopeEnum THIS = _$incomeRequestRecurringScopeEnum_THIS;
  @BuiltValueEnumConst(wireName: r'THIS_AND_FOLLOWING')
  static const IncomeRequestRecurringScopeEnum THIS_AND_FOLLOWING = _$incomeRequestRecurringScopeEnum_THIS_AND_FOLLOWING;

  static Serializer<IncomeRequestRecurringScopeEnum> get serializer => _$incomeRequestRecurringScopeEnumSerializer;

  const IncomeRequestRecurringScopeEnum._(String name): super(name);

  static BuiltSet<IncomeRequestRecurringScopeEnum> get values => _$incomeRequestRecurringScopeEnumValues;
  static IncomeRequestRecurringScopeEnum valueOf(String name) => _$incomeRequestRecurringScopeEnumValueOf(name);
}

