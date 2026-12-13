//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/user.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'auth_tokens.g.dart';

/// AuthTokens
///
/// Properties:
/// * [accessToken] 
/// * [accessTokenExpiresAt] 
/// * [refreshToken] 
/// * [refreshTokenExpiresAt] 
/// * [tokenType] 
/// * [user] 
@BuiltValue()
abstract class AuthTokens implements Built<AuthTokens, AuthTokensBuilder> {
  @BuiltValueField(wireName: r'accessToken')
  String get accessToken;

  @BuiltValueField(wireName: r'accessTokenExpiresAt')
  DateTime get accessTokenExpiresAt;

  @BuiltValueField(wireName: r'refreshToken')
  String get refreshToken;

  @BuiltValueField(wireName: r'refreshTokenExpiresAt')
  DateTime get refreshTokenExpiresAt;

  @BuiltValueField(wireName: r'tokenType')
  AuthTokensTokenTypeEnum get tokenType;
  // enum tokenTypeEnum {  Bearer,  };

  @BuiltValueField(wireName: r'user')
  User get user;

  AuthTokens._();

  factory AuthTokens([void updates(AuthTokensBuilder b)]) = _$AuthTokens;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AuthTokensBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AuthTokens> get serializer => _$AuthTokensSerializer();
}

class _$AuthTokensSerializer implements PrimitiveSerializer<AuthTokens> {
  @override
  final Iterable<Type> types = const [AuthTokens, _$AuthTokens];

  @override
  final String wireName = r'AuthTokens';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AuthTokens object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'accessToken';
    yield serializers.serialize(
      object.accessToken,
      specifiedType: const FullType(String),
    );
    yield r'accessTokenExpiresAt';
    yield serializers.serialize(
      object.accessTokenExpiresAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'refreshToken';
    yield serializers.serialize(
      object.refreshToken,
      specifiedType: const FullType(String),
    );
    yield r'refreshTokenExpiresAt';
    yield serializers.serialize(
      object.refreshTokenExpiresAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'tokenType';
    yield serializers.serialize(
      object.tokenType,
      specifiedType: const FullType(AuthTokensTokenTypeEnum),
    );
    yield r'user';
    yield serializers.serialize(
      object.user,
      specifiedType: const FullType(User),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AuthTokens object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AuthTokensBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'accessToken':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.accessToken = valueDes;
          break;
        case r'accessTokenExpiresAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.accessTokenExpiresAt = valueDes;
          break;
        case r'refreshToken':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.refreshToken = valueDes;
          break;
        case r'refreshTokenExpiresAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.refreshTokenExpiresAt = valueDes;
          break;
        case r'tokenType':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AuthTokensTokenTypeEnum),
          ) as AuthTokensTokenTypeEnum;
          result.tokenType = valueDes;
          break;
        case r'user':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(User),
          ) as User;
          result.user.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AuthTokens deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AuthTokensBuilder();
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


class AuthTokensTokenTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Bearer')
  static const AuthTokensTokenTypeEnum bearer = _$authTokensTokenTypeEnum_bearer;

  static Serializer<AuthTokensTokenTypeEnum> get serializer => _$authTokensTokenTypeEnumSerializer;

  const AuthTokensTokenTypeEnum._(String name): super(name);

  static BuiltSet<AuthTokensTokenTypeEnum> get values => _$authTokensTokenTypeEnumValues;
  static AuthTokensTokenTypeEnum valueOf(String name) => _$authTokensTokenTypeEnumValueOf(name);
}

