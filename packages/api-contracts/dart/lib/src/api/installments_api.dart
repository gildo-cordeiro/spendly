//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:spendly_api/src/api_util.dart';
import 'package:spendly_api/src/model/api_problem.dart';
import 'package:spendly_api/src/model/installment_schedule.dart';

class InstallmentsApi {

  final Dio _dio;

  final Serializers _serializers;

  const InstallmentsApi(this._dio, this._serializers);

  /// Parcelas por mês: quanto vence em cada mês e quando cada compra parcelada acaba
  /// Considera as compras parceladas do perfil ativo que ainda têm parcela pendente a partir do mês inicial; compras já quitadas ficam de fora. Sem &#x60;months&#x60;, vai até o mês da última parcela.
  ///
  /// Parameters:
  /// * [from] - Mês inicial; padrão é o mês atual
  /// * [months] - Quantidade de meses de 1 a 60; ausente significa até a última parcela
  /// * [profile] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [InstallmentSchedule] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<InstallmentSchedule>> getInstallmentSchedule({ 
    String? from,
    int? months,
    String? profile = 'PERSONAL',
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/v1/installments/schedule';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'bearerAuth',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (from != null) r'from': encodeQueryParameter(_serializers, from, const FullType(String)),
      if (months != null) r'months': encodeQueryParameter(_serializers, months, const FullType(int)),
      if (profile != null) r'profile': encodeQueryParameter(_serializers, profile, const FullType(String)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    InstallmentSchedule? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(InstallmentSchedule),
      ) as InstallmentSchedule;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<InstallmentSchedule>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

}
