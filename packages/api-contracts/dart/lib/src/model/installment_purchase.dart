//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/date.dart';
import 'package:spendly_api/src/model/category.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'installment_purchase.g.dart';

/// InstallmentPurchase
///
/// Properties:
/// * [amountCents] - Valor da parcela que vence no mês seguinte, em centavos
/// * [category] 
/// * [description] 
/// * [dueDate] 
/// * [expenseId] 
/// * [installmentCount] 
/// * [nextNumber] - Número da parcela que vence no mês seguinte
/// * [paidCount] - Parcelas já pagas da compra
/// * [remainingCount] - Parcelas que restam depois da que vence no mês seguinte
@BuiltValue()
abstract class InstallmentPurchase implements Built<InstallmentPurchase, InstallmentPurchaseBuilder> {
  /// Valor da parcela que vence no mês seguinte, em centavos
  @BuiltValueField(wireName: r'amountCents')
  int get amountCents;

  @BuiltValueField(wireName: r'category')
  Category get category;

  @BuiltValueField(wireName: r'description')
  String get description;

  @BuiltValueField(wireName: r'dueDate')
  Date get dueDate;

  @BuiltValueField(wireName: r'expenseId')
  String get expenseId;

  @BuiltValueField(wireName: r'installmentCount')
  int get installmentCount;

  /// Número da parcela que vence no mês seguinte
  @BuiltValueField(wireName: r'nextNumber')
  int get nextNumber;

  /// Parcelas já pagas da compra
  @BuiltValueField(wireName: r'paidCount')
  int get paidCount;

  /// Parcelas que restam depois da que vence no mês seguinte
  @BuiltValueField(wireName: r'remainingCount')
  int get remainingCount;

  InstallmentPurchase._();

  factory InstallmentPurchase([void updates(InstallmentPurchaseBuilder b)]) = _$InstallmentPurchase;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InstallmentPurchaseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<InstallmentPurchase> get serializer => _$InstallmentPurchaseSerializer();
}

class _$InstallmentPurchaseSerializer implements PrimitiveSerializer<InstallmentPurchase> {
  @override
  final Iterable<Type> types = const [InstallmentPurchase, _$InstallmentPurchase];

  @override
  final String wireName = r'InstallmentPurchase';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InstallmentPurchase object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amountCents';
    yield serializers.serialize(
      object.amountCents,
      specifiedType: const FullType(int),
    );
    yield r'category';
    yield serializers.serialize(
      object.category,
      specifiedType: const FullType(Category),
    );
    yield r'description';
    yield serializers.serialize(
      object.description,
      specifiedType: const FullType(String),
    );
    yield r'dueDate';
    yield serializers.serialize(
      object.dueDate,
      specifiedType: const FullType(Date),
    );
    yield r'expenseId';
    yield serializers.serialize(
      object.expenseId,
      specifiedType: const FullType(String),
    );
    yield r'installmentCount';
    yield serializers.serialize(
      object.installmentCount,
      specifiedType: const FullType(int),
    );
    yield r'nextNumber';
    yield serializers.serialize(
      object.nextNumber,
      specifiedType: const FullType(int),
    );
    yield r'paidCount';
    yield serializers.serialize(
      object.paidCount,
      specifiedType: const FullType(int),
    );
    yield r'remainingCount';
    yield serializers.serialize(
      object.remainingCount,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    InstallmentPurchase object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required InstallmentPurchaseBuilder result,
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
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Category),
          ) as Category;
          result.category.replace(valueDes);
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.description = valueDes;
          break;
        case r'dueDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.dueDate = valueDes;
          break;
        case r'expenseId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.expenseId = valueDes;
          break;
        case r'installmentCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.installmentCount = valueDes;
          break;
        case r'nextNumber':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.nextNumber = valueDes;
          break;
        case r'paidCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.paidCount = valueDes;
          break;
        case r'remainingCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.remainingCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  InstallmentPurchase deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InstallmentPurchaseBuilder();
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


