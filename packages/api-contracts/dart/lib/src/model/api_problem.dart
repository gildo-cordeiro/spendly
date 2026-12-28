//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/error_code.dart';
import 'package:built_collection/built_collection.dart';
import 'package:spendly_api/src/model/field_violation.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'api_problem.g.dart';

/// ApiProblem
///
/// Properties:
/// * [code] 
/// * [detail] 
/// * [errors] 
/// * [instance] 
/// * [status] 
/// * [title] 
/// * [type] 
@BuiltValue()
abstract class ApiProblem implements Built<ApiProblem, ApiProblemBuilder> {
  @BuiltValueField(wireName: r'code')
  ErrorCode get code;
  // enum codeEnum {  BAD_REQUEST,  VALIDATION_FAILED,  UNAUTHORIZED,  FORBIDDEN,  NOT_FOUND,  METHOD_NOT_ALLOWED,  NOT_ACCEPTABLE,  CONFLICT,  PAYLOAD_TOO_LARGE,  UNSUPPORTED_MEDIA_TYPE,  TOO_MANY_REQUESTS,  EMAIL_ALREADY_REGISTERED,  CATEGORY_NAME_TAKEN,  CATEGORY_IN_USE,  INVALID_CATEGORY,  INVALID_PAYER,  CARD_NAME_TAKEN,  INVALID_CARD,  INVALID_INSTALLMENTS,  EXPENSE_HAS_PAID_INSTALLMENTS,  INVALID_PERCENTAGES,  NO_PREVIOUS_PLAN,  INVALID_PERIOD,  INVALID_SCHEDULE_MONTHS,  ALREADY_IN_SHARED_ACCOUNT,  SHARED_ACCOUNT_FULL,  GOAL_ARCHIVED,  GOAL_RESERVE_EXISTS,  GOAL_INSUFFICIENT_FUNDS,  GOAL_NOT_RESERVE,  GOAL_ADJUSTMENT_DATE_INVALID,  GOAL_CONTRIBUTION_AUTOMATIC,  INCOME_LINKED_TO_GOAL,  GOAL_CONTRIBUTION_KIND_INVALID,  GOAL_TARGET_REQUIRED,  INVALID_OAUTH_REQUEST,  TOO_MANY_LOGIN_ATTEMPTS,  INVITATION_TOO_SOON,  INVALID_INVITATION,  INVALID_PASSWORD_RESET_TOKEN,  INVALID_VERIFICATION_TOKEN,  INVALID_CREDENTIALS,  INVALID_CURRENT_PASSWORD,  INVALID_REFRESH_TOKEN,  INTERNAL_ERROR,  };

  @BuiltValueField(wireName: r'detail')
  String? get detail;

  @BuiltValueField(wireName: r'errors')
  BuiltList<FieldViolation>? get errors;

  @BuiltValueField(wireName: r'instance')
  String? get instance;

  @BuiltValueField(wireName: r'status')
  int get status;

  @BuiltValueField(wireName: r'title')
  String get title;

  @BuiltValueField(wireName: r'type')
  String get type;

  ApiProblem._();

  factory ApiProblem([void updates(ApiProblemBuilder b)]) = _$ApiProblem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ApiProblemBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ApiProblem> get serializer => _$ApiProblemSerializer();
}

class _$ApiProblemSerializer implements PrimitiveSerializer<ApiProblem> {
  @override
  final Iterable<Type> types = const [ApiProblem, _$ApiProblem];

  @override
  final String wireName = r'ApiProblem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ApiProblem object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(ErrorCode),
    );
    if (object.detail != null) {
      yield r'detail';
      yield serializers.serialize(
        object.detail,
        specifiedType: const FullType(String),
      );
    }
    if (object.errors != null) {
      yield r'errors';
      yield serializers.serialize(
        object.errors,
        specifiedType: const FullType(BuiltList, [FullType(FieldViolation)]),
      );
    }
    if (object.instance != null) {
      yield r'instance';
      yield serializers.serialize(
        object.instance,
        specifiedType: const FullType(String),
      );
    }
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(int),
    );
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ApiProblem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ApiProblemBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ErrorCode),
          ) as ErrorCode;
          result.code = valueDes;
          break;
        case r'detail':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.detail = valueDes;
          break;
        case r'errors':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(FieldViolation)]),
          ) as BuiltList<FieldViolation>?;
          if (valueDes == null) continue;
          result.errors.replace(valueDes);
          break;
        case r'instance':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.instance = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.status = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.type = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ApiProblem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ApiProblemBuilder();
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


