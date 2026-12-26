import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/couple_alerts/couple_alerts_repository.dart';
import 'package:spendly/core/couple_alerts/couple_alerts_service.dart';
import 'package:spendly/core/couple_alerts/push_messaging.dart';
import 'package:spendly/core/shared_account/shared_account_repository.dart';
import 'package:spendly/features/couple_alerts/couple_alerts_cubit.dart';

import '../../support/fake_api.dart';

class FakePushMessaging implements PushMessaging {
  FakePushMessaging({this.permitted = true, this.isAvailable = true});

  bool permitted;
  final bool isAvailable;
  final refreshes = StreamController<String>.broadcast();

  @override
  bool get available => isAvailable;

  @override
  Future<bool> hasPermission() async => permitted;

  @override
  Future<bool> requestPermission() async => permitted;

  @override
  Future<String?> token() async => 'token-do-aparelho';

  @override
  Stream<String> get tokenRefreshes => refreshes.stream;

  @override
  Stream<void> get taps => const Stream.empty();

  @override
  Future<bool> launchedByPush() async => false;
}

Map<String, Object?> alertsJson({
  bool enabled = true,
  bool expenses = true,
  bool incomes = true,
  bool invoices = true,
  bool showAmount = true,
  bool categoryLimits = true,
  bool reserveYield = true,
}) => {
  'enabled': enabled,
  'expenses': expenses,
  'incomes': incomes,
  'invoices': invoices,
  'showAmount': showAmount,
  'categoryLimits': categoryLimits,
  'reserveYield': reserveYield,
};

void main() {
  late FakeApi api;
  late CoupleAlertsRepository repository;
  late SharedAccountRepository accounts;

  setUp(() async {
    api = FakeApi();
    final auth = await signedInRepository(api);
    repository = CoupleAlertsRepository(auth);
    accounts = SharedAccountRepository(auth);
    api.on('GET /v1/shared-account', (_) => (404, problem(404, 'NOT_FOUND')));
    api.on('GET /v1/account/couple-alerts', (_) => (200, alertsJson()));
    api.on('PUT /v1/account/devices', (_) => (204, null));
    api.on('DELETE /v1/account/devices', (_) => (204, null));
  });

  CoupleAlertsCubit build(FakePushMessaging messaging) => CoupleAlertsCubit(
    repository,
    CoupleAlertsService(repository, messaging),
    accounts,
  );

  test('carrega as preferências e a permissão do aparelho', () async {
    final cubit = build(FakePushMessaging(permitted: false));
    await cubit.load();

    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.preferences.expenses, isTrue);
    expect(cubit.state.permitted, isFalse);
    expect(cubit.state.hasCouple, isFalse);
  });

  test('mudar uma preferência envia todas à API', () async {
    api.on(
      'PUT /v1/account/couple-alerts',
      (_) => (200, alertsJson(incomes: false)),
    );
    final cubit = build(FakePushMessaging());
    await cubit.load();
    await cubit.setIncomes(false);

    expect(cubit.state.preferences.incomes, isFalse);
    final body = api.requestsTo('PUT /v1/account/couple-alerts').single.data;
    expect(body, containsPair('incomes', false));
    expect(body, containsPair('expenses', true));
  });

  test('desligar o aviso do rendimento envia reserveYield', () async {
    api.on(
      'PUT /v1/account/couple-alerts',
      (_) => (200, alertsJson(reserveYield: false)),
    );
    final cubit = build(FakePushMessaging());
    await cubit.load();
    await cubit.setReserveYield(false);

    expect(cubit.state.preferences.reserveYield, isFalse);
    expect(
      api.requestsTo('PUT /v1/account/couple-alerts').single.data,
      containsPair('reserveYield', false),
    );
  });

  test('desligar o aviso de limite envia categoryLimits', () async {
    api.on(
      'PUT /v1/account/couple-alerts',
      (_) => (200, alertsJson(categoryLimits: false)),
    );
    final cubit = build(FakePushMessaging());
    await cubit.load();
    await cubit.setCategoryLimits(false);

    expect(cubit.state.preferences.categoryLimits, isFalse);
    expect(
      api.requestsTo('PUT /v1/account/couple-alerts').single.data,
      containsPair('categoryLimits', false),
    );
  });

  test('falha ao salvar volta a preferência anterior', () async {
    api.on(
      'PUT /v1/account/couple-alerts',
      (_) => (500, problem(500, 'INTERNAL_ERROR')),
    );
    final cubit = build(FakePushMessaging());
    await cubit.load();
    await cubit.setShowAmount(false);

    expect(cubit.state.preferences.showAmount, isTrue);
    expect(cubit.state.message, isNotNull);
  });

  test('ligar os avisos pede a permissão e registra o aparelho', () async {
    api.on(
      'GET /v1/account/couple-alerts',
      (_) => (200, alertsJson(enabled: false)),
    );
    api.on('PUT /v1/account/couple-alerts', (_) => (200, alertsJson()));
    final messaging = FakePushMessaging(permitted: false);
    final cubit = build(messaging);
    await cubit.load();
    messaging.permitted = true;
    await cubit.setEnabled(true);

    expect(cubit.state.preferences.enabled, isTrue);
    expect(cubit.state.permitted, isTrue);
    expect(
      api.requestsTo('PUT /v1/account/devices').single.data,
      containsPair('token', 'token-do-aparelho'),
    );
  });

  test('permissão negada mostra o aviso e não registra o aparelho', () async {
    final cubit = build(FakePushMessaging(permitted: false));
    await cubit.load();
    await cubit.allowNotifications();

    expect(cubit.state.permitted, isFalse);
    expect(cubit.state.message, contains('permissão'));
    expect(api.requestsTo('PUT /v1/account/devices'), isEmpty);
  });

  test('sync só registra se a permissão já foi concedida', () async {
    final denied = FakePushMessaging(permitted: false);
    await CoupleAlertsService(repository, denied).sync();
    expect(api.requestsTo('PUT /v1/account/devices'), isEmpty);

    final granted = FakePushMessaging();
    await CoupleAlertsService(repository, granted).sync();
    expect(api.requestsTo('PUT /v1/account/devices'), hasLength(1));
  });

  test('sync sem Firebase não faz nada', () async {
    await CoupleAlertsService(
      repository,
      FakePushMessaging(isAvailable: false),
    ).sync();
    expect(api.requestsTo('PUT /v1/account/devices'), isEmpty);
  });

  test('sair tira o aparelho dos avisos', () async {
    final service = CoupleAlertsService(repository, FakePushMessaging());
    await service.disconnect();

    expect(
      api.requestsTo('DELETE /v1/account/devices').single.data,
      containsPair('token', 'token-do-aparelho'),
    );
  });
}
