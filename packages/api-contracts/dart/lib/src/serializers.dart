//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_import

import 'package:one_of_serializer/any_of_serializer.dart';
import 'package:one_of_serializer/one_of_serializer.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:built_value/standard_json_plugin.dart';
import 'package:built_value/iso_8601_date_time_serializer.dart';
import 'package:spendly_api/src/date_serializer.dart';
import 'package:spendly_api/src/model/date.dart';

import 'package:spendly_api/src/model/api_problem.dart';
import 'package:spendly_api/src/model/confirm_email_request.dart';
import 'package:spendly_api/src/model/error_code.dart';
import 'package:spendly_api/src/model/field_violation.dart';
import 'package:spendly_api/src/model/register_request.dart';
import 'package:spendly_api/src/model/resend_verification_request.dart';
import 'package:spendly_api/src/model/user.dart';

part 'serializers.g.dart';

@SerializersFor([
  ApiProblem,
  ConfirmEmailRequest,
  ErrorCode,
  FieldViolation,
  RegisterRequest,
  ResendVerificationRequest,
  User,
])
Serializers serializers = (_$serializers.toBuilder()
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(FieldViolation)]),
        () => ListBuilder<FieldViolation>(),
      )
      ..add(const OneOfSerializer())
      ..add(const AnyOfSerializer())
      ..add(const DateSerializer())
      ..add(Iso8601DateTimeSerializer())
    ).build();

Serializers standardSerializers =
    (serializers.toBuilder()..addPlugin(StandardJsonPlugin())).build();
