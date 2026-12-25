import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/app_lock/app_lock_settings.dart';
import 'package:spendly/core/app_lock/app_lock_store.dart';
import 'package:spendly/features/app_lock/app_lock_cubit.dart';

import '../../support/fake_api.dart';

void main() {
  late MemoryAppLockStore store;
  late FakeDeviceAuthenticator authenticator;
  late FakeScreenProtection protection;
  late DateTime now;

  setUp(() {
    store = MemoryAppLockStore();
    authenticator = FakeDeviceAuthenticator();
    protection = FakeScreenProtection();
    now = DateTime(2026, 12, 25, 10);
  });

  AppLockCubit build([AppLockSettings initial = const AppLockSettings()]) =>
      AppLockCubit(
        store: store,
        authenticator: authenticator,
        screenProtection: protection,
        initial: initial,
        clock: () => now,
      );

  test('começa travada só quando a trava está ligada', () {
    expect(build().state.locked, isFalse);
    final locked = build(const AppLockSettings(enabled: true));
    expect(locked.state.locked, isTrue);
    expect(protection.secure, isTrue);
  });

  test('ligar confirma no aparelho, guarda e protege a tela', () async {
    final cubit = build();

    await cubit.enable();

    expect(cubit.state.settings.enabled, isTrue);
    expect(cubit.state.locked, isFalse);
    expect((await store.read()).enabled, isTrue);
    expect(protection.secure, isTrue);
  });

  test('sem bloqueio de tela no celular não liga e avisa', () async {
    authenticator.supported = false;
    final cubit = build();

    await cubit.enable();

    expect(cubit.state.settings.enabled, isFalse);
    expect(cubit.state.message, contains('bloqueio de tela'));
    expect(authenticator.attempts, 0);
  });

  test('confirmação recusada ao ligar deixa a trava desligada', () async {
    authenticator.succeeds = false;
    final cubit = build();

    await cubit.enable();

    expect(cubit.state.settings.enabled, isFalse);
    expect((await store.read()).enabled, isFalse);
  });

  test('desligar pede confirmação e libera a tela', () async {
    final cubit = build(const AppLockSettings(enabled: true));
    await cubit.unlock();

    authenticator.succeeds = false;
    await cubit.disable();
    expect(cubit.state.settings.enabled, isTrue);

    authenticator.succeeds = true;
    await cubit.disable();
    expect(cubit.state.settings.enabled, isFalse);
    expect(protection.secure, isFalse);
  });

  test('desbloquear com sucesso libera; com falha continua travada', () async {
    final cubit = build(const AppLockSettings(enabled: true));

    authenticator.succeeds = false;
    await cubit.unlock();
    expect(cubit.state.locked, isTrue);
    expect(cubit.state.message, isNotNull);

    authenticator.succeeds = true;
    await cubit.unlock();
    expect(cubit.state.locked, isFalse);
    expect(cubit.state.message, isNull);
  });

  test('trava ao voltar só depois do tempo escolhido', () async {
    final cubit = build(const AppLockSettings(enabled: true));
    await cubit.unlock();

    cubit.appLeft();
    now = now.add(const Duration(seconds: 30));
    cubit.appReturned();
    expect(cubit.state.locked, isFalse);

    cubit.appLeft();
    now = now.add(const Duration(minutes: 2));
    cubit.appReturned();
    expect(cubit.state.locked, isTrue);
  });

  test('pausa de menos de 1 segundo não conta como sair do app', () async {
    final cubit = build(
      const AppLockSettings(enabled: true, timeout: Duration.zero),
    );
    await cubit.unlock();

    cubit.appLeft();
    now = now.add(const Duration(milliseconds: 300));
    cubit.appReturned();

    expect(cubit.state.locked, isFalse);
  });

  test('tempo imediato trava a cada saída do app', () async {
    final cubit = build(
      const AppLockSettings(enabled: true, timeout: Duration.zero),
    );
    await cubit.unlock();

    cubit.appLeft();
    now = now.add(const Duration(seconds: 2));
    cubit.appReturned();

    expect(cubit.state.locked, isTrue);
  });

  test('desligada, nunca trava ao voltar', () {
    final cubit = build();

    cubit.appLeft();
    now = now.add(const Duration(hours: 1));
    cubit.appReturned();

    expect(cubit.state.locked, isFalse);
  });

  test('mudar o tempo é guardado', () async {
    final cubit = build(const AppLockSettings(enabled: true));

    await cubit.setTimeout(const Duration(minutes: 5));

    expect((await store.read()).timeout, const Duration(minutes: 5));
  });

  test('ao sair da conta a trava é liberada', () {
    final cubit = build(const AppLockSettings(enabled: true));

    cubit.sessionEnded();

    expect(cubit.state.locked, isFalse);
  });
}
