// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_code.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ErrorCode _$BAD_REQUEST = const ErrorCode._('BAD_REQUEST');
const ErrorCode _$VALIDATION_FAILED = const ErrorCode._('VALIDATION_FAILED');
const ErrorCode _$UNAUTHORIZED = const ErrorCode._('UNAUTHORIZED');
const ErrorCode _$FORBIDDEN = const ErrorCode._('FORBIDDEN');
const ErrorCode _$NOT_FOUND = const ErrorCode._('NOT_FOUND');
const ErrorCode _$METHOD_NOT_ALLOWED = const ErrorCode._('METHOD_NOT_ALLOWED');
const ErrorCode _$NOT_ACCEPTABLE = const ErrorCode._('NOT_ACCEPTABLE');
const ErrorCode _$CONFLICT = const ErrorCode._('CONFLICT');
const ErrorCode _$PAYLOAD_TOO_LARGE = const ErrorCode._('PAYLOAD_TOO_LARGE');
const ErrorCode _$UNSUPPORTED_MEDIA_TYPE =
    const ErrorCode._('UNSUPPORTED_MEDIA_TYPE');
const ErrorCode _$TOO_MANY_REQUESTS = const ErrorCode._('TOO_MANY_REQUESTS');
const ErrorCode _$INTERNAL_ERROR = const ErrorCode._('INTERNAL_ERROR');

ErrorCode _$valueOf(String name) {
  switch (name) {
    case 'BAD_REQUEST':
      return _$BAD_REQUEST;
    case 'VALIDATION_FAILED':
      return _$VALIDATION_FAILED;
    case 'UNAUTHORIZED':
      return _$UNAUTHORIZED;
    case 'FORBIDDEN':
      return _$FORBIDDEN;
    case 'NOT_FOUND':
      return _$NOT_FOUND;
    case 'METHOD_NOT_ALLOWED':
      return _$METHOD_NOT_ALLOWED;
    case 'NOT_ACCEPTABLE':
      return _$NOT_ACCEPTABLE;
    case 'CONFLICT':
      return _$CONFLICT;
    case 'PAYLOAD_TOO_LARGE':
      return _$PAYLOAD_TOO_LARGE;
    case 'UNSUPPORTED_MEDIA_TYPE':
      return _$UNSUPPORTED_MEDIA_TYPE;
    case 'TOO_MANY_REQUESTS':
      return _$TOO_MANY_REQUESTS;
    case 'INTERNAL_ERROR':
      return _$INTERNAL_ERROR;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ErrorCode> _$values = BuiltSet<ErrorCode>(const <ErrorCode>[
  _$BAD_REQUEST,
  _$VALIDATION_FAILED,
  _$UNAUTHORIZED,
  _$FORBIDDEN,
  _$NOT_FOUND,
  _$METHOD_NOT_ALLOWED,
  _$NOT_ACCEPTABLE,
  _$CONFLICT,
  _$PAYLOAD_TOO_LARGE,
  _$UNSUPPORTED_MEDIA_TYPE,
  _$TOO_MANY_REQUESTS,
  _$INTERNAL_ERROR,
]);

class _$ErrorCodeMeta {
  const _$ErrorCodeMeta();
  ErrorCode get BAD_REQUEST => _$BAD_REQUEST;
  ErrorCode get VALIDATION_FAILED => _$VALIDATION_FAILED;
  ErrorCode get UNAUTHORIZED => _$UNAUTHORIZED;
  ErrorCode get FORBIDDEN => _$FORBIDDEN;
  ErrorCode get NOT_FOUND => _$NOT_FOUND;
  ErrorCode get METHOD_NOT_ALLOWED => _$METHOD_NOT_ALLOWED;
  ErrorCode get NOT_ACCEPTABLE => _$NOT_ACCEPTABLE;
  ErrorCode get CONFLICT => _$CONFLICT;
  ErrorCode get PAYLOAD_TOO_LARGE => _$PAYLOAD_TOO_LARGE;
  ErrorCode get UNSUPPORTED_MEDIA_TYPE => _$UNSUPPORTED_MEDIA_TYPE;
  ErrorCode get TOO_MANY_REQUESTS => _$TOO_MANY_REQUESTS;
  ErrorCode get INTERNAL_ERROR => _$INTERNAL_ERROR;
  ErrorCode valueOf(String name) => _$valueOf(name);
  BuiltSet<ErrorCode> get values => _$values;
}

abstract class _$ErrorCodeMixin {
  // ignore: non_constant_identifier_names
  _$ErrorCodeMeta get ErrorCode => const _$ErrorCodeMeta();
}

Serializer<ErrorCode> _$errorCodeSerializer = _$ErrorCodeSerializer();

class _$ErrorCodeSerializer implements PrimitiveSerializer<ErrorCode> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'BAD_REQUEST': 'BAD_REQUEST',
    'VALIDATION_FAILED': 'VALIDATION_FAILED',
    'UNAUTHORIZED': 'UNAUTHORIZED',
    'FORBIDDEN': 'FORBIDDEN',
    'NOT_FOUND': 'NOT_FOUND',
    'METHOD_NOT_ALLOWED': 'METHOD_NOT_ALLOWED',
    'NOT_ACCEPTABLE': 'NOT_ACCEPTABLE',
    'CONFLICT': 'CONFLICT',
    'PAYLOAD_TOO_LARGE': 'PAYLOAD_TOO_LARGE',
    'UNSUPPORTED_MEDIA_TYPE': 'UNSUPPORTED_MEDIA_TYPE',
    'TOO_MANY_REQUESTS': 'TOO_MANY_REQUESTS',
    'INTERNAL_ERROR': 'INTERNAL_ERROR',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'BAD_REQUEST': 'BAD_REQUEST',
    'VALIDATION_FAILED': 'VALIDATION_FAILED',
    'UNAUTHORIZED': 'UNAUTHORIZED',
    'FORBIDDEN': 'FORBIDDEN',
    'NOT_FOUND': 'NOT_FOUND',
    'METHOD_NOT_ALLOWED': 'METHOD_NOT_ALLOWED',
    'NOT_ACCEPTABLE': 'NOT_ACCEPTABLE',
    'CONFLICT': 'CONFLICT',
    'PAYLOAD_TOO_LARGE': 'PAYLOAD_TOO_LARGE',
    'UNSUPPORTED_MEDIA_TYPE': 'UNSUPPORTED_MEDIA_TYPE',
    'TOO_MANY_REQUESTS': 'TOO_MANY_REQUESTS',
    'INTERNAL_ERROR': 'INTERNAL_ERROR',
  };

  @override
  final Iterable<Type> types = const <Type>[ErrorCode];
  @override
  final String wireName = 'ErrorCode';

  @override
  Object serialize(Serializers serializers, ErrorCode object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ErrorCode deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ErrorCode.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
