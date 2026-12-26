//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'couple_alerts_request.g.dart';

/// CoupleAlertsRequest
///
/// Properties:
/// * [categoryLimits] 
/// * [enabled] 
/// * [expenses] 
/// * [incomes] 
/// * [invoices] 
/// * [reserveYield] 
/// * [showAmount] 
@BuiltValue()
abstract class CoupleAlertsRequest implements Built<CoupleAlertsRequest, CoupleAlertsRequestBuilder> {
  @BuiltValueField(wireName: r'categoryLimits')
  bool? get categoryLimits;

  @BuiltValueField(wireName: r'enabled')
  bool get enabled;

  @BuiltValueField(wireName: r'expenses')
  bool get expenses;

  @BuiltValueField(wireName: r'incomes')
  bool get incomes;

  @BuiltValueField(wireName: r'invoices')
  bool get invoices;

  @BuiltValueField(wireName: r'reserveYield')
  bool? get reserveYield;

  @BuiltValueField(wireName: r'showAmount')
  bool get showAmount;

  CoupleAlertsRequest._();

  factory CoupleAlertsRequest([void updates(CoupleAlertsRequestBuilder b)]) = _$CoupleAlertsRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CoupleAlertsRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CoupleAlertsRequest> get serializer => _$CoupleAlertsRequestSerializer();
}

class _$CoupleAlertsRequestSerializer implements PrimitiveSerializer<CoupleAlertsRequest> {
  @override
  final Iterable<Type> types = const [CoupleAlertsRequest, _$CoupleAlertsRequest];

  @override
  final String wireName = r'CoupleAlertsRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CoupleAlertsRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.categoryLimits != null) {
      yield r'categoryLimits';
      yield serializers.serialize(
        object.categoryLimits,
        specifiedType: const FullType(bool),
      );
    }
    yield r'enabled';
    yield serializers.serialize(
      object.enabled,
      specifiedType: const FullType(bool),
    );
    yield r'expenses';
    yield serializers.serialize(
      object.expenses,
      specifiedType: const FullType(bool),
    );
    yield r'incomes';
    yield serializers.serialize(
      object.incomes,
      specifiedType: const FullType(bool),
    );
    yield r'invoices';
    yield serializers.serialize(
      object.invoices,
      specifiedType: const FullType(bool),
    );
    if (object.reserveYield != null) {
      yield r'reserveYield';
      yield serializers.serialize(
        object.reserveYield,
        specifiedType: const FullType(bool),
      );
    }
    yield r'showAmount';
    yield serializers.serialize(
      object.showAmount,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CoupleAlertsRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CoupleAlertsRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'categoryLimits':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.categoryLimits = valueDes;
          break;
        case r'enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.enabled = valueDes;
          break;
        case r'expenses':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.expenses = valueDes;
          break;
        case r'incomes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.incomes = valueDes;
          break;
        case r'invoices':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.invoices = valueDes;
          break;
        case r'reserveYield':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.reserveYield = valueDes;
          break;
        case r'showAmount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.showAmount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CoupleAlertsRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CoupleAlertsRequestBuilder();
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


