import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:spendly/core/api/api_client.dart';
import 'package:spendly/core/app_lock/device_authenticator.dart';
import 'package:spendly/core/app_lock/screen_protection.dart';
import 'package:spendly/core/auth/auth_repository.dart';
import 'package:spendly/core/auth/refresh_token_store.dart';
import 'package:spendly/core/preferences/theme_mode_store.dart';
import 'package:spendly/core/reminders/reminder_scheduler.dart';
import 'package:spendly/core/reminders/reminder_settings.dart';
import 'package:spendly/core/reminders/reminder_store.dart';

typedef FakeReply = FutureOr<(int, Object?)> Function(RequestOptions request);

/// API falsa no adaptador do Dio: exercita o cliente gerado sem rede.
class FakeApi implements HttpClientAdapter {
  final routes = <String, FakeReply>{};
  final requests = <RequestOptions>[];

  void on(String route, FakeReply reply) => routes[route] = reply;

  void offline(String route) => routes[route] = (request) =>
      throw DioException.connectionError(
        requestOptions: request,
        reason: 'offline',
      );

  List<RequestOptions> requestsTo(String route) => [
    for (final request in requests)
      if ('${request.method} ${request.path}' == route) request,
  ];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final reply = routes['${options.method} ${options.path}'];
    final (status, body) = reply == null
        ? (404, problem(404, 'NOT_FOUND'))
        : await reply(options);
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [
          status >= 400 ? 'application/problem+json' : 'application/json',
        ],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class MemoryTokenStore implements RefreshTokenStore {
  MemoryTokenStore([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}

class MemoryThemeModeStore implements ThemeModeStore {
  MemoryThemeModeStore([this.mode]);

  ThemeMode? mode;

  @override
  Future<ThemeMode?> read() async => mode;

  @override
  Future<void> write(ThemeMode mode) async => this.mode = mode;
}

class MemoryReminderStore implements ReminderStore {
  MemoryReminderStore([this.settings = const ReminderSettings()]);

  ReminderSettings settings;

  @override
  Future<ReminderSettings> read() async => settings;

  @override
  Future<void> write(ReminderSettings settings) async =>
      this.settings = settings;
}

class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({this.permitted = true, this.launched = false});

  bool permitted;
  bool launched;
  final scheduled = <ReminderSettings>[];
  final tapController = StreamController<void>.broadcast();

  @override
  Stream<void> get taps => tapController.stream;

  @override
  Future<bool> launchedByReminder() async => launched;

  @override
  Future<bool> hasPermission() async => permitted;

  @override
  Future<bool> requestPermission() async => permitted;

  @override
  Future<void> schedule(ReminderSettings settings) async =>
      scheduled.add(settings);

  @override
  Future<void> cancel() async {}

  var reviewScheduled = false;
  var launchedReview = false;
  final reviewTapController = StreamController<void>.broadcast();

  @override
  Stream<void> get reviewTaps => reviewTapController.stream;

  @override
  Future<bool> launchedByReview() async => launchedReview;

  @override
  Future<void> scheduleReview(int hour, int minute) async =>
      reviewScheduled = true;

  @override
  Future<void> cancelReview() async => reviewScheduled = false;
}

ApiClient fakeClient(FakeApi api) => ApiClient.withDio(
  Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = api,
);

AuthRepository fakeRepository(
  FakeApi api,
  MemoryTokenStore store, {
  DateTime Function()? now,
}) => AuthRepository(
  apiClient: fakeClient(api),
  tokenStore: store,
  now: now ?? () => DateTime.utc(2026, 12, 14, 12),
);

Map<String, Object?> userJson({
  String name = 'Gildo Cordeiro',
  String email = 'gildo@example.com',
  bool emailVerified = true,
}) => {
  'id': '6f1c9a52-1d2b-4b7e-9f1e-0a6c2c1d3e4f',
  'name': name,
  'email': email,
  'emailVerified': emailVerified,
};

Map<String, Object?> tokensJson({
  String accessToken = 'access-1',
  String refreshToken = 'refresh-1',
  DateTime? accessTokenExpiresAt,
  Map<String, Object?>? user,
}) => {
  'accessToken': accessToken,
  'accessTokenExpiresAt':
      (accessTokenExpiresAt ?? DateTime.utc(2026, 12, 14, 12, 15))
          .toIso8601String(),
  'refreshToken': refreshToken,
  'refreshTokenExpiresAt': DateTime.utc(2027, 1, 13).toIso8601String(),
  'tokenType': 'Bearer',
  'user': user ?? userJson(),
};

Map<String, Object?> problem(int status, String code, [String? detail]) => {
  'type': 'urn:spendly:problem:${code.toLowerCase()}',
  'title': code,
  'status': status,
  'code': code,
  'detail': ?detail,
};

Future<AuthRepository> signedInRepository(FakeApi api) async {
  api.on('POST /v1/auth/login', (_) => (200, tokensJson()));
  final repository = fakeRepository(api, MemoryTokenStore());
  await repository.signIn(email: 'gildo@example.com', password: 'x');
  return repository;
}

Map<String, Object?> categoryJson({
  String id = 'c0000000-0000-4000-8000-000000000001',
  String name = 'Alimentação',
  String icon = 'shopping_cart',
  String budgetGroup = 'NEEDS',
  String kind = 'EXPENSE',
  bool archived = false,
  int? monthlyLimitCents,
}) => {
  'id': id,
  'name': name,
  'color': '#2E9E6B',
  'icon': icon,
  'budgetGroup': budgetGroup,
  'kind': kind,
  'archived': archived,
  'monthlyLimitCents': ?monthlyLimitCents,
};

Map<String, Object?> cardJson({
  String id = 'd0000000-0000-4000-8000-000000000001',
  String name = 'Nubank',
  String brand = 'MASTERCARD',
  String? lastDigits = '1234',
  int closingDay = 25,
  int dueDay = 5,
  bool archived = false,
}) => {
  'id': id,
  'name': name,
  'brand': brand,
  'lastDigits': lastDigits,
  'color': '#5275D8',
  'closingDay': closingDay,
  'dueDay': dueDay,
  'archived': archived,
};

Map<String, Object?> expenseJson({
  String id = 'e0000000-0000-4000-8000-000000000001',
  String description = 'Mercado',
  int amountCents = 12990,
  int installmentCount = 1,
  String paymentMethod = 'PIX',
  String date = '2026-12-10',
  Map<String, Object?>? category,
  Map<String, Object?>? card,
  List<Map<String, Object?>>? installments,
}) => {
  'id': id,
  'card': ?card,
  'description': description,
  'amountCents': amountCents,
  'installmentCount': installmentCount,
  'firstInstallmentNumber': 1,
  'recurring': false,
  'paymentMethod': paymentMethod,
  'date': date,
  'createdAt': DateTime.utc(2026, 12, 10, 15).toIso8601String(),
  'category': category ?? categoryJson(),
  'registeredBy': {
    'id': '6f1c9a52-1d2b-4b7e-9f1e-0a6c2c1d3e4f',
    'name': 'Gildo Cordeiro',
  },
  'paidBy': {
    'id': '6f1c9a52-1d2b-4b7e-9f1e-0a6c2c1d3e4f',
    'name': 'Gildo Cordeiro',
  },
  'installments':
      installments ??
      [installmentJson(amountCents: amountCents, dueDate: date)],
};

Map<String, Object?> installmentJson({
  int number = 1,
  int amountCents = 12990,
  String dueDate = '2026-12-10',
  bool paid = false,
}) => {
  'number': number,
  'amountCents': amountCents,
  'dueDate': dueDate,
  'paid': paid,
};

Map<String, Object?> monthlyExpenseJson(
  Map<String, Object?> expense, {
  int installment = 1,
}) => {
  'expense': expense,
  'installment': (expense['installments']! as List)[installment - 1],
};

Map<String, Object?> summaryJson({
  String month = '2026-12',
  int totalCents = 42990,
  int paidCents = 30000,
  int pendingCents = 12990,
  List<Map<String, Object?>> byCategory = const [],
  List<Map<String, Object?>> upcomingInstallments = const [],
  List<Map<String, Object?>> byRegistrant = const [],
  int? incomeCents,
  int? availableBalanceCents,
  int transfersCents = 0,
  Map<String, Object?>? budget,
  Map<String, Object?>? forecast,
  Map<String, Object?>? spendable,
  bool spendableSetupPending = false,
}) => {
  'month': month,
  'previousMonth': '2026-11',
  'nextMonth': '2027-01',
  'totalCents': totalCents,
  'paidCents': paidCents,
  'pendingCents': pendingCents,
  'byBudgetGroup': <Object>[],
  'byCategory': byCategory,
  'upcomingInstallments': upcomingInstallments,
  'byRegistrant': byRegistrant,
  'incomeCents': incomeCents,
  'transfersCents': transfersCents,
  'availableBalanceCents': availableBalanceCents,
  'budget': budget,
  'nextMonthInstallments': {'totalCents': 0, 'purchases': <Object>[]},
  'nextMonthRecurring': {'totalCents': 0, 'items': <Object>[]},
  'committedCents': 0,
  'spendable': spendable,
  'spendableSetupPending': spendableSetupPending,
  'forecast':
      forecast ??
      {
        'incomeCents': 0,
        'transfersCents': 0,
        'spentCents': 0,
        'upcomingInstallmentsCents': 0,
        'upcomingFixedCents': 0,
        'balanceCents': 0,
        'upcomingTotalCents': 0,
        'dailyTotals': <Object>[],
        'shares': {
          'spentBasisPoints': 0,
          'upcomingInstallmentsBasisPoints': 0,
          'upcomingFixedBasisPoints': 0,
          'transfersBasisPoints': 0,
          'balanceBasisPoints': 0,
        },
        'upcoming': <Object>[],
        'periods': <Object>[],
        'overdueCents': 0,
      },
};

Map<String, Object?> categoryShareJson({
  Map<String, Object?>? category,
  int totalCents = 12990,
  int shareBasisPoints = 3022,
}) => {
  'category': category ?? categoryJson(),
  'totalCents': totalCents,
  'shareBasisPoints': shareBasisPoints,
};

Map<String, Object?> upcomingInstallmentJson({
  String expenseId = 'e0000000-0000-4000-8000-000000000001',
  String description = 'Geladeira',
  int number = 3,
  int installmentCount = 3,
  int amountCents = 100000,
  String dueDate = '2027-01-10',
  Map<String, Object?>? category,
}) => {
  'expenseId': expenseId,
  'description': description,
  'number': number,
  'installmentCount': installmentCount,
  'firstInstallmentNumber': 1,
  'amountCents': amountCents,
  'dueDate': dueDate,
  'category': category ?? categoryJson(),
};

Map<String, Object?> categorySpendingJson({
  Map<String, Object?>? category,
  int totalCents = 12990,
  Map<String, Object?>? limit,
}) => {
  'category': category ?? categoryJson(),
  'totalCents': totalCents,
  'limit': ?limit,
};

Map<String, Object?> categoryChangeJson({
  Map<String, Object?>? category,
  int totalCents = 108000,
  int previousTotalCents = 90000,
  int? changeBasisPoints = 2000,
  String trend = 'UP',
}) => {
  'category': category ?? categoryJson(),
  'totalCents': totalCents,
  'previousTotalCents': previousTotalCents,
  'differenceCents': totalCents - previousTotalCents,
  'changeBasisPoints': ?changeBasisPoints,
  'trend': trend,
};

Map<String, Object?> categoryComparisonJson({
  List<Map<String, Object?>> items = const [],
  Map<String, Object?>? biggestIncrease,
  Map<String, Object?>? biggestDecrease,
}) => {
  'month': '2026-12',
  'previousMonth': '2026-11',
  'totalCents': 0,
  'previousTotalCents': 0,
  'differenceCents': 0,
  'items': items,
  'biggestIncrease': ?biggestIncrease,
  'biggestDecrease': ?biggestDecrease,
};

Map<String, Object?> budgetStatusJson({
  int amountCents = 400000,
  int balanceCents = 235000,
  int usedBasisPoints = 4125,
}) => {
  'amountCents': amountCents,
  'balanceCents': balanceCents,
  'usedBasisPoints': usedBasisPoints,
};

Map<String, Object?> groupIndicatorJson(
  String group, {
  int basisPoints = 5000,
  int plannedCents = 250000,
  int usedCents = 100000,
  int usedBasisPoints = 4000,
  String status = 'ON_TRACK',
}) => {
  'budgetGroup': group,
  'basisPoints': basisPoints,
  'plannedCents': plannedCents,
  'usedCents': usedCents,
  'remainingCents': plannedCents - usedCents,
  'usedBasisPoints': usedBasisPoints,
  'status': status,
};

Map<String, Object?> planJson({
  String month = '2026-12',
  int incomeCents = 500000,
  int spendingCeilingCents = 400000,
  int unclassifiedCents = 0,
  List<Map<String, Object?>>? groups,
}) => {
  'month': month,
  'incomeCents': incomeCents,
  'spendingCeilingCents': spendingCeilingCents,
  'unclassifiedCents': unclassifiedCents,
  'groups':
      groups ??
      [
        groupIndicatorJson('NEEDS'),
        groupIndicatorJson(
          'WANTS',
          basisPoints: 3000,
          plannedCents: 150000,
          usedCents: 165000,
          usedBasisPoints: 11000,
          status: 'EXCEEDED',
        ),
        groupIndicatorJson(
          'SAVINGS',
          basisPoints: 2000,
          plannedCents: 100000,
          usedCents: 0,
          usedBasisPoints: 0,
        ),
      ],
};

Map<String, Object?> planWithoutIncomeJson({String month = '2026-12'}) =>
    planJson(
      month: month,
      incomeCents: 0,
      spendingCeilingCents: 0,
      groups: [
        groupIndicatorJson(
          'NEEDS',
          plannedCents: 0,
          usedCents: 0,
          usedBasisPoints: 0,
        ),
        groupIndicatorJson(
          'WANTS',
          basisPoints: 3000,
          plannedCents: 0,
          usedCents: 0,
          usedBasisPoints: 0,
        ),
        groupIndicatorJson(
          'SAVINGS',
          basisPoints: 2000,
          plannedCents: 0,
          usedCents: 0,
          usedBasisPoints: 0,
        ),
      ],
    );

Map<String, Object?> incomeJson({
  String id = 'i0000000-0000-4000-8000-000000000001',
  String description = 'Salário',
  int amountCents = 500000,
  String date = '2026-12-05',
  String referenceMonth = '2026-12',
  bool recurring = false,
}) => {
  'id': id,
  'description': description,
  'amountCents': amountCents,
  'date': date,
  'referenceMonth': referenceMonth,
  'recurring': recurring,
  'createdAt': '2026-12-05T10:00:00Z',
};

Map<String, Object?> goalJson({
  String id = 'a0000000-0000-4000-8000-000000000001',
  String name = 'Viagem',
  int targetCents = 100000,
  int savedCents = 25000,
  int progressBasisPoints = 2500,
  String status = 'IN_PROGRESS',
  String? deadline,
  bool archived = false,
  bool emergencyReserve = false,
  int? reserveTargetMonths,
  int? monthlyEssentialCents,
  int? coverageMonthsHundredths,
  int? cdiPercent,
  Map<String, Object?>? yieldEstimate,
}) => {
  'id': id,
  'name': name,
  'targetCents': targetCents,
  'deadline': deadline,
  'emergencyReserve': emergencyReserve,
  'reserveTargetMonths': reserveTargetMonths,
  'monthlyEssentialCents': monthlyEssentialCents,
  'coverageMonthsHundredths': coverageMonthsHundredths,
  'savedCents': savedCents,
  'remainingCents': targetCents > savedCents ? targetCents - savedCents : 0,
  'progressBasisPoints': progressBasisPoints,
  'status': status,
  'archived': archived,
  'createdAt': '2026-12-01T10:00:00Z',
  'cdiPercent': cdiPercent,
  'yieldEstimate': yieldEstimate,
};

Map<String, Object?> yieldEstimateJson() => {
  'sinceDate': '2026-12-26',
  'grossCents': 6470,
  'iofCents': 0,
  'irCents': 1456,
  'netCents': 5014,
  'cdiPercent': 100,
  'cdiAnnualBasisPoints': 1365,
  'ratesUpTo': '2027-01-23',
};

Map<String, Object?> goalDetailJson({
  Map<String, Object?>? goal,
  List<Map<String, Object?>>? contributions,
}) => {
  'goal': goal ?? goalJson(),
  'contributions': contributions ?? [contributionJson()],
};

Map<String, Object?> contributionJson({
  String id = 'b0000000-0000-4000-8000-000000000001',
  int amountCents = 25000,
  String date = '2026-12-02',
  String? note,
  String? kind,
  bool automatic = false,
}) => {
  'id': id,
  'amountCents': amountCents,
  'date': date,
  'note': note,
  'kind': kind ?? (amountCents < 0 ? 'WITHDRAWAL' : 'DEPOSIT'),
  'registeredBy': '6f1c9a52-1d2b-4b7e-9f1e-0a6c2c1d3e4f',
  'registeredByName': 'Gildo Cordeiro',
  'automatic': automatic,
  'createdAt': '2026-12-02T10:00:00Z',
};

Map<String, Object?> moodJson({
  String mood = 'CALM',
  String message = 'Tudo sob controle.',
}) => {
  'month': '2026-12',
  'mood': mood,
  'message': message,
  'reasons': [
    {
      'code': 'ON_TRACK',
      'message': 'Você usou 40% do orçamento.',
      'usedBasisPoints': 4000,
    },
  ],
  'criteria': {
    'nearLimitBasisPoints': 8000,
    'healthyBasisPoints': 5000,
    'goalToleranceBasisPoints': 2000,
  },
};

class FakeDeviceAuthenticator implements DeviceAuthenticator {
  FakeDeviceAuthenticator({this.supported = true, this.succeeds = true});

  bool supported;
  bool succeeds;
  var attempts = 0;

  @override
  Future<bool> isSupported() async => supported;

  @override
  Future<bool> authenticate(String reason) async {
    attempts++;
    return succeeds;
  }
}

class FakeScreenProtection implements ScreenProtection {
  bool? secure;

  @override
  Future<void> setSecure({required bool secure}) async => this.secure = secure;
}

const scheduleCardId = 'd0000000-0000-4000-8000-000000000001';
const scheduleChairId = 'e0000000-0000-4000-8000-000000000002';

Map<String, Object?> scheduleItemJson({
  String expenseId = 'e0000000-0000-4000-8000-000000000001',
  String description = 'Celular',
  String? cardId = scheduleCardId,
  int number = 2,
  int installmentCount = 2,
  int amountCents = 20000,
  String dueDate = '2027-02-10',
  bool paid = false,
  bool last = true,
}) => {
  'expenseId': expenseId,
  'description': description,
  'category': categoryJson(),
  'cardId': cardId,
  'number': number,
  'installmentCount': installmentCount,
  'amountCents': amountCents,
  'dueDate': dueDate,
  'paid': paid,
  'last': last,
};

Map<String, Object?> scheduleMonthJson({
  required String month,
  List<Map<String, Object?>> items = const [],
}) {
  int sum(Iterable<Map<String, Object?>> rows) =>
      rows.fold(0, (total, i) => total + (i['amountCents']! as int));
  final ending = items.where((i) => i['last']! as bool).toList();
  final cardIds = {for (final i in items) i['cardId'] as String?};
  return {
    'month': month,
    'totalCents': sum(items),
    'pendingCents': sum(items),
    'endingCents': sum(ending),
    'endingCount': ending.length,
    'byCard': [
      for (final cardId in cardIds)
        {
          'cardId': cardId,
          'totalCents': sum(items.where((i) => i['cardId'] == cardId)),
          'pendingCents': sum(items.where((i) => i['cardId'] == cardId)),
          'endingCents': sum(ending.where((i) => i['cardId'] == cardId)),
          'endingCount': ending.where((i) => i['cardId'] == cardId).length,
        },
    ],
    'items': items,
  };
}

Map<String, Object?> schedulePurchaseJson({
  String expenseId = 'e0000000-0000-4000-8000-000000000001',
  String description = 'Celular',
  String? cardId = scheduleCardId,
  int installmentCount = 2,
  int nextNumber = 1,
  int installmentCents = 20000,
  int remainingCents = 40000,
  String lastDueDate = '2027-02-10',
}) => {
  'expenseId': expenseId,
  'description': description,
  'category': categoryJson(),
  'cardId': cardId,
  'installmentCount': installmentCount,
  'paidCount': nextNumber - 1,
  'nextNumber': nextNumber,
  'installmentCents': installmentCents,
  'nextDueDate': '2027-01-10',
  'remainingCents': remainingCents,
  'lastDueDate': lastDueDate,
};

Map<String, Object?> installmentScheduleJson({
  List<Map<String, Object?>>? months,
  List<Map<String, Object?>>? purchases,
  List<Map<String, Object?>>? cards,
}) => {
  'from': '2027-01',
  'cards': cards ?? [cardJson()],
  'months':
      months ??
      [
        scheduleMonthJson(
          month: '2027-01',
          items: [
            scheduleItemJson(
              number: 1,
              last: false,
              dueDate: '2027-01-10',
              amountCents: 30000,
            ),
            scheduleItemJson(
              expenseId: scheduleChairId,
              description: 'Cadeira',
              cardId: null,
              number: 1,
              last: false,
              dueDate: '2027-01-10',
              amountCents: 5000,
            ),
          ],
        ),
        scheduleMonthJson(
          month: '2027-02',
          items: [
            scheduleItemJson(),
            scheduleItemJson(
              expenseId: scheduleChairId,
              description: 'Cadeira',
              cardId: null,
              amountCents: 5000,
            ),
          ],
        ),
        scheduleMonthJson(month: '2027-03'),
      ],
  'purchases':
      purchases ??
      [
        schedulePurchaseJson(),
        schedulePurchaseJson(
          expenseId: scheduleChairId,
          description: 'Cadeira',
          cardId: null,
          installmentCents: 5000,
          remainingCents: 10000,
        ),
      ],
};
