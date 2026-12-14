//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:spendly_api/src/model/user.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'web_auth_tokens.g.dart';

/// WebAuthTokens
///
/// Properties:
/// * [accessToken] 
/// * [accessTokenExpiresAt] 
/// * [tokenType] 
/// * [user] 
@BuiltValue()
abstract class WebAuthTokens implements Built<WebAuthTokens, WebAuthTokensBuilder> {
  @BuiltValueField(wireName: r'accessToken')
  String get accessToken;

  @BuiltValueField(wireName: r'accessTokenExpiresAt')
  DateTime get accessTokenExpiresAt;

  @BuiltValueField(wireName: r'tokenType')
  WebAuthTokensTokenTypeEnum get tokenType;
  // enum tokenTypeEnum {  Bearer,  };

  @BuiltValueField(wireName: r'user')
  User get user;

  WebAuthTokens._();

  factory WebAuthTokens([void updates(WebAuthTokensBuilder b)]) = _$WebAuthTokens;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WebAuthTokensBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<WebAuthTokens> get serializer => _$WebAuthTokensSerializer();
}

class _$WebAuthTokensSerializer implements PrimitiveSerializer<WebAuthTokens> {
  @override
  final Iterable<Type> types = const [WebAuthTokens, _$WebAuthTokens];

  @override
  final String wireName = r'WebAuthTokens';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WebAuthTokens object, {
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
    yield r'tokenType';
    yield serializers.serialize(
      object.tokenType,
      specifiedType: const FullType(WebAuthTokensTokenTypeEnum),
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
    WebAuthTokens object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WebAuthTokensBuilder result,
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
        case r'tokenType':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(WebAuthTokensTokenTypeEnum),
          ) as WebAuthTokensTokenTypeEnum;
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
  WebAuthTokens deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WebAuthTokensBuilder();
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


class WebAuthTokensTokenTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'Bearer')
  static const WebAuthTokensTokenTypeEnum bearer = _$webAuthTokensTokenTypeEnum_bearer;

  static Serializer<WebAuthTokensTokenTypeEnum> get serializer => _$webAuthTokensTokenTypeEnumSerializer;

  const WebAuthTokensTokenTypeEnum._(String name): super(name);

  static BuiltSet<WebAuthTokensTokenTypeEnum> get values => _$webAuthTokensTokenTypeEnumValues;
  static WebAuthTokensTokenTypeEnum valueOf(String name) => _$webAuthTokensTokenTypeEnumValueOf(name);
}

