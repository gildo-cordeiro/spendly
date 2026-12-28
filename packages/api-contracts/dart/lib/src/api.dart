//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'package:dio/dio.dart';
import 'package:built_value/serializer.dart';
import 'package:spendly_api/src/serializers.dart';
import 'package:spendly_api/src/auth/api_key_auth.dart';
import 'package:spendly_api/src/auth/basic_auth.dart';
import 'package:spendly_api/src/auth/bearer_auth.dart';
import 'package:spendly_api/src/auth/oauth.dart';
import 'package:spendly_api/src/api/account_api.dart';
import 'package:spendly_api/src/api/account_balance_api.dart';
import 'package:spendly_api/src/api/auth_api.dart';
import 'package:spendly_api/src/api/auth_web_api.dart';
import 'package:spendly_api/src/api/cards_api.dart';
import 'package:spendly_api/src/api/categories_api.dart';
import 'package:spendly_api/src/api/connectors_api.dart';
import 'package:spendly_api/src/api/expenses_api.dart';
import 'package:spendly_api/src/api/goals_api.dart';
import 'package:spendly_api/src/api/history_api.dart';
import 'package:spendly_api/src/api/incomes_api.dart';
import 'package:spendly_api/src/api/installments_api.dart';
import 'package:spendly_api/src/api/mood_api.dart';
import 'package:spendly_api/src/api/plans_api.dart';
import 'package:spendly_api/src/api/salary_days_api.dart';
import 'package:spendly_api/src/api/settlement_api.dart';
import 'package:spendly_api/src/api/shared_account_api.dart';
import 'package:spendly_api/src/api/summaries_api.dart';

class SpendlyApi {
  static const String basePath = r'http://localhost';

  final Dio dio;
  final Serializers serializers;

  SpendlyApi({
    Dio? dio,
    Serializers? serializers,
    String? basePathOverride,
    List<Interceptor>? interceptors,
  })  : this.serializers = serializers ?? standardSerializers,
        this.dio = dio ??
            Dio(BaseOptions(
              baseUrl: basePathOverride ?? basePath,
              connectTimeout: const Duration(milliseconds: 5000),
              receiveTimeout: const Duration(milliseconds: 3000),
            )) {
    if (interceptors == null) {
      this.dio.interceptors.addAll([
        OAuthInterceptor(),
        BasicAuthInterceptor(),
        BearerAuthInterceptor(),
        ApiKeyAuthInterceptor(),
      ]);
    } else {
      this.dio.interceptors.addAll(interceptors);
    }
  }

  void setOAuthToken(String name, String token) {
    if (this.dio.interceptors.any((i) => i is OAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is OAuthInterceptor) as OAuthInterceptor).tokens[name] = token;
    }
  }

  /// Removes the OAuth token associated with the given [name].
  ///
  /// If no [OAuthInterceptor] is registered or no token exists for the given
  /// [name], this method has no effect.
  void removeOAuthToken(String name) {
    if (this.dio.interceptors.any((i) => i is OAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is OAuthInterceptor) as OAuthInterceptor).tokens.remove(name);
    }
  }

  void setBearerAuth(String name, String token) {
    if (this.dio.interceptors.any((i) => i is BearerAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BearerAuthInterceptor) as BearerAuthInterceptor).tokens[name] = token;
    }
  }

  /// Removes the bearer authentication token associated with the given [name].
  ///
  /// If no [BearerAuthInterceptor] is registered or no token exists for the
  /// given [name], this method has no effect.
  void removeBearerAuth(String name) {
    if (this.dio.interceptors.any((i) => i is BearerAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BearerAuthInterceptor) as BearerAuthInterceptor).tokens.remove(name);
    }
  }

  void setBasicAuth(String name, String username, String password) {
    if (this.dio.interceptors.any((i) => i is BasicAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BasicAuthInterceptor) as BasicAuthInterceptor).authInfo[name] = BasicAuthInfo(username, password);
    }
  }

  /// Removes the basic authentication credentials associated with the given [name].
  ///
  /// If no [BasicAuthInterceptor] is registered or no credentials exist for the
  /// given [name], this method has no effect.
  void removeBasicAuth(String name) {
    if (this.dio.interceptors.any((i) => i is BasicAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BasicAuthInterceptor) as BasicAuthInterceptor).authInfo.remove(name);
    }
  }

  void setApiKey(String name, String apiKey) {
    if (this.dio.interceptors.any((i) => i is ApiKeyAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((element) => element is ApiKeyAuthInterceptor) as ApiKeyAuthInterceptor).apiKeys[name] = apiKey;
    }
  }

  /// Removes the API key associated with the given [name].
  ///
  /// If no [ApiKeyAuthInterceptor] is registered or no API key exists for the
  /// given [name], this method has no effect.
  void removeApiKey(String name) {
    if (this.dio.interceptors.any((i) => i is ApiKeyAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((element) => element is ApiKeyAuthInterceptor) as ApiKeyAuthInterceptor).apiKeys.remove(name);
    }
  }

  /// Get AccountApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AccountApi getAccountApi() {
    return AccountApi(dio, serializers);
  }

  /// Get AccountBalanceApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AccountBalanceApi getAccountBalanceApi() {
    return AccountBalanceApi(dio, serializers);
  }

  /// Get AuthApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AuthApi getAuthApi() {
    return AuthApi(dio, serializers);
  }

  /// Get AuthWebApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AuthWebApi getAuthWebApi() {
    return AuthWebApi(dio, serializers);
  }

  /// Get CardsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CardsApi getCardsApi() {
    return CardsApi(dio, serializers);
  }

  /// Get CategoriesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CategoriesApi getCategoriesApi() {
    return CategoriesApi(dio, serializers);
  }

  /// Get ConnectorsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  ConnectorsApi getConnectorsApi() {
    return ConnectorsApi(dio, serializers);
  }

  /// Get ExpensesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  ExpensesApi getExpensesApi() {
    return ExpensesApi(dio, serializers);
  }

  /// Get GoalsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  GoalsApi getGoalsApi() {
    return GoalsApi(dio, serializers);
  }

  /// Get HistoryApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  HistoryApi getHistoryApi() {
    return HistoryApi(dio, serializers);
  }

  /// Get IncomesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  IncomesApi getIncomesApi() {
    return IncomesApi(dio, serializers);
  }

  /// Get InstallmentsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  InstallmentsApi getInstallmentsApi() {
    return InstallmentsApi(dio, serializers);
  }

  /// Get MoodApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  MoodApi getMoodApi() {
    return MoodApi(dio, serializers);
  }

  /// Get PlansApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  PlansApi getPlansApi() {
    return PlansApi(dio, serializers);
  }

  /// Get SalaryDaysApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  SalaryDaysApi getSalaryDaysApi() {
    return SalaryDaysApi(dio, serializers);
  }

  /// Get SettlementApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  SettlementApi getSettlementApi() {
    return SettlementApi(dio, serializers);
  }

  /// Get SharedAccountApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  SharedAccountApi getSharedAccountApi() {
    return SharedAccountApi(dio, serializers);
  }

  /// Get SummariesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  SummariesApi getSummariesApi() {
    return SummariesApi(dio, serializers);
  }
}
