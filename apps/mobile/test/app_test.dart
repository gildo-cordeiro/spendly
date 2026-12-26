import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/app.dart';
import 'package:spendly/app/theme/spendly_palette.dart';
import 'package:spendly/core/app_lock/app_lock_settings.dart';
import 'package:spendly/core/auth/auth_repository.dart';
import 'package:spendly/core/date/reference_month.dart';
import 'package:spendly/core/quick_entry/quick_entry_source.dart';

import 'support/fake_api.dart';

const login = 'POST /v1/auth/login';
const register = 'POST /v1/auth/register';
const refresh = 'POST /v1/auth/refresh';
const logout = 'POST /v1/auth/logout';

class FakeQuickEntrySource implements QuickEntrySource {
  FakeQuickEntrySource([this.pending]);

  QuickEntryKind? pending;
  final _opens = StreamController<void>.broadcast();

  @override
  Stream<void> get opens => _opens.stream;

  @override
  Future<QuickEntryKind?> consume() async {
    final kind = pending;
    pending = null;
    return kind;
  }

  void tap(QuickEntryKind kind) {
    pending = kind;
    _opens.add(null);
  }
}

void main() {
  late FakeApi api;
  late MemoryTokenStore store;
  late AuthRepository repository;
  late MemoryThemeModeStore themeStore;
  late FakeReminderScheduler scheduler;

  setUp(() {
    api = FakeApi();
    store = MemoryTokenStore();
    repository = fakeRepository(api, store);
    themeStore = MemoryThemeModeStore();
    scheduler = FakeReminderScheduler();
  });

  tearDown(() => repository.dispose());

  Future<void> pumpApp(
    WidgetTester tester, {
    QuickEntrySource? quickEntry,
    FakeDeviceAuthenticator? authenticator,
    AppLockSettings appLock = const AppLockSettings(),
  }) async {
    await tester.pumpWidget(
      SpendlyApp(
        initialMonth: const ReferenceMonth(2026, 12),
        authRepository: repository,
        themeModeStore: themeStore,
        reminderStore: MemoryReminderStore(),
        reminderScheduler: scheduler,
        quickEntry: quickEntry,
        initialThemeMode: themeStore.mode ?? ThemeMode.system,
        deviceAuthenticator:
            authenticator ?? FakeDeviceAuthenticator(supported: false),
        initialAppLock: appLock,
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('com sessão guardada abre no resumo com o nome no topo', (
    tester,
  ) async {
    store.token = 'refresh-0';
    api
      ..on(refresh, (_) => (200, tokensJson()))
      ..on('GET /v1/summaries/2026-12', (_) => (200, summaryJson()));

    await pumpApp(tester);

    expect(find.text('Olá, Gildo'), findsOneWidget);
    expect(find.text('dez. 2026'), findsOneWidget);
    expect(find.text('DESPESAS'), findsOneWidget);
    expect(find.text('R\$ 429,90'), findsWidgets);
  });

  testWidgets('tocar no lembrete com sessão abre o formulário de despesa', (
    tester,
  ) async {
    store.token = 'refresh-0';
    api
      ..on(refresh, (_) => (200, tokensJson()))
      ..on('GET /v1/summaries/2026-12', (_) => (200, summaryJson()))
      ..on('GET /v1/categories', (_) => (200, <Object>[]));
    scheduler.launched = true;

    await pumpApp(tester);

    expect(find.text('Nova despesa'), findsOneWidget);
  });

  testWidgets(
    'com a trava ligada, o lembrete só aparece depois de desbloquear',
    (tester) async {
      store.token = 'refresh-0';
      api
        ..on(refresh, (_) => (200, tokensJson()))
        ..on('GET /v1/summaries/2026-12', (_) => (200, summaryJson()))
        ..on('GET /v1/categories', (_) => (200, <Object>[]));
      scheduler.launched = true;
      final authenticator = FakeDeviceAuthenticator(succeeds: false);

      await pumpApp(
        tester,
        authenticator: authenticator,
        appLock: const AppLockSettings(enabled: true),
      );

      expect(find.text('Spendly bloqueado'), findsOneWidget);
      expect(find.text('Nova despesa').hitTestable(), findsNothing);

      authenticator.succeeds = true;
      await tester.tap(find.widgetWithText(FilledButton, 'Desbloquear'));
      await tester.pumpAndSettle();

      expect(find.text('Spendly bloqueado'), findsNothing);
      expect(find.text('Nova despesa'), findsOneWidget);
    },
  );

  testWidgets('sair da conta pela tela de trava volta ao login', (
    tester,
  ) async {
    store.token = 'refresh-0';
    api
      ..on(refresh, (_) => (200, tokensJson()))
      ..on('GET /v1/summaries/2026-12', (_) => (200, summaryJson()))
      ..on(logout, (_) => (204, null));

    await pumpApp(
      tester,
      authenticator: FakeDeviceAuthenticator(succeeds: false),
      appLock: const AppLockSettings(enabled: true),
    );
    await tester.tap(find.text('Sair da conta'));
    await tester.pumpAndSettle();

    expect(find.text('Spendly bloqueado'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
  });

  testWidgets('atalho da tela inicial abre o formulário de despesa', (
    tester,
  ) async {
    store.token = 'refresh-0';
    api
      ..on(refresh, (_) => (200, tokensJson()))
      ..on('GET /v1/summaries/2026-12', (_) => (200, summaryJson()))
      ..on('GET /v1/categories', (_) => (200, <Object>[]));

    await pumpApp(
      tester,
      quickEntry: FakeQuickEntrySource(QuickEntryKind.expense),
    );

    expect(find.text('Nova despesa'), findsOneWidget);
  });

  testWidgets('toque no widget com o app aberto abre o formulário de receita', (
    tester,
  ) async {
    store.token = 'refresh-0';
    api
      ..on(refresh, (_) => (200, tokensJson()))
      ..on('GET /v1/summaries/2026-12', (_) => (200, summaryJson()))
      ..on('GET /v1/categories', (_) => (200, <Object>[]));
    final quickEntry = FakeQuickEntrySource();
    await pumpApp(tester, quickEntry: quickEntry);
    expect(find.text('Nova receita'), findsNothing);

    quickEntry.tap(QuickEntryKind.income);
    await tester.pumpAndSettle();

    expect(find.text('Nova receita'), findsOneWidget);
  });

  testWidgets('pedido do widget sem sessão espera o login e depois abre', (
    tester,
  ) async {
    api
      ..on(login, (_) => (200, tokensJson()))
      ..on('GET /v1/summaries/2026-12', (_) => (200, summaryJson()))
      ..on('GET /v1/categories', (_) => (200, <Object>[]));

    await pumpApp(
      tester,
      quickEntry: FakeQuickEntrySource(QuickEntryKind.expense),
    );
    expect(find.text('Nova despesa'), findsNothing);

    await tester.enterText(field('E-mail'), 'gildo@example.com');
    await tester.enterText(field('Senha'), 'segredo123');
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Nova despesa'), findsOneWidget);
  });

  testWidgets(
    'com a trava ligada, o widget só abre o formulário após desbloquear',
    (tester) async {
      store.token = 'refresh-0';
      api
        ..on(refresh, (_) => (200, tokensJson()))
        ..on('GET /v1/summaries/2026-12', (_) => (200, summaryJson()))
        ..on('GET /v1/categories', (_) => (200, <Object>[]));
      final authenticator = FakeDeviceAuthenticator(succeeds: false);

      await pumpApp(
        tester,
        quickEntry: FakeQuickEntrySource(QuickEntryKind.expense),
        authenticator: authenticator,
        appLock: const AppLockSettings(enabled: true),
      );

      expect(find.text('Spendly bloqueado'), findsOneWidget);
      expect(find.text('Nova despesa').hitTestable(), findsNothing);

      authenticator.succeeds = true;
      await tester.tap(find.widgetWithText(FilledButton, 'Desbloquear'));
      await tester.pumpAndSettle();

      expect(find.text('Nova despesa'), findsOneWidget);
    },
  );

  testWidgets('sem sessão pede login e valida o formato antes de enviar', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.enterText(field('E-mail'), 'gildo');
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pump();

    expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsOneWidget);
    expect(api.requests, isEmpty);
  });

  testWidgets('esqueci minha senha: pede o link, redefine e volta ao login', (
    tester,
  ) async {
    api
      ..on('POST /v1/auth/password-reset/request', (_) => (202, null))
      ..on('POST /v1/auth/password-reset/confirm', (_) => (204, null));
    await pumpApp(tester);

    await tester.tap(find.text('Esqueci minha senha'));
    await tester.pumpAndSettle();
    await tester.enterText(field('E-mail'), 'gildo@example.com');
    await tester.tap(find.widgetWithText(FilledButton, 'Enviar link'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Se houver uma conta'), findsOneWidget);

    await tester.tap(find.text('Já tenho o link ou código'));
    await tester.pumpAndSettle();
    await tester.enterText(
      field('Link ou código do e-mail'),
      'https://spendly.example/redefinir-senha?token=abc',
    );
    await tester.enterText(field('Nova senha'), 'nova-senha-1');
    await tester.tap(find.widgetWithText(FilledButton, 'Redefinir senha'));
    await tester.pumpAndSettle();

    expect(
      find.text('Senha redefinida. Entre com a nova senha.'),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
  });

  testWidgets('redefinir senha valida o formato antes de enviar', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Esqueci minha senha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Já tenho o link ou código'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Nova senha'), 'curta');
    await tester.tap(find.widgetWithText(FilledButton, 'Redefinir senha'));
    await tester.pump();

    expect(find.text('Cole o link ou código do e-mail.'), findsOneWidget);
    expect(
      find.text('A senha precisa ter pelo menos 8 caracteres.'),
      findsOneWidget,
    );
    expect(api.requests, isEmpty);
  });

  testWidgets('entra, vê o aviso de e-mail e sai', (tester) async {
    api.on(
      login,
      (_) => (200, tokensJson(user: userJson(emailVerified: false))),
    );
    api.on(logout, (_) => (204, null));
    await pumpApp(tester);

    await tester.enterText(field('E-mail'), 'gildo@example.com');
    await tester.enterText(field('Senha'), 'segredo123');
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Gildo'), findsOneWidget);
    expect(find.textContaining('Confirme seu e-mail'), findsOneWidget);

    await tester.tap(find.byTooltip('Conta de Gildo Cordeiro'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sair'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
    expect(store.token, isNull);
    expect(api.requestsTo(logout), hasLength(1));
  });

  testWidgets('"Já confirmei" tira o aviso quando o e-mail foi confirmado', (
    tester,
  ) async {
    store.token = 'refresh-0';
    api.on(
      refresh,
      (_) => (200, tokensJson(user: userJson(emailVerified: false))),
    );
    api.on('GET /v1/account', (_) => (200, userJson()));
    await pumpApp(tester);
    expect(find.textContaining('Confirme seu e-mail'), findsOneWidget);

    await tester.tap(find.text('Já confirmei'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Confirme seu e-mail'), findsNothing);
  });

  testWidgets('troca para o modo escuro pela conta e guarda a escolha', (
    tester,
  ) async {
    store.token = 'refresh-0';
    api
      ..on(refresh, (_) => (200, tokensJson()))
      ..on('GET /v1/summaries/2026-12', (_) => (200, summaryJson()));
    await pumpApp(tester);

    ThemeMode appThemeMode() =>
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;
    expect(appThemeMode(), ThemeMode.system);

    await tester.tap(find.byTooltip('Conta de Gildo Cordeiro'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Configurações'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Configurações'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();

    expect(appThemeMode(), ThemeMode.dark);
    expect(themeStore.mode, ThemeMode.dark);
    final context = tester.element(find.text('Escuro'));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(context.palette, SpendlyPalette.dark);
  });

  testWidgets('abre Avisos pelas Configurações', (tester) async {
    store.token = 'refresh-0';
    api
      ..on(refresh, (_) => (200, tokensJson()))
      ..on('GET /v1/summaries/2026-12', (_) => (200, summaryJson()))
      ..on(
        'GET /v1/account/couple-alerts',
        (_) => (
          200,
          {
            'enabled': true,
            'expenses': true,
            'incomes': true,
            'invoices': true,
            'showAmount': true,
            'categoryLimits': true,
            'reserveYield': true,
          },
        ),
      );
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Conta de Gildo Cordeiro'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Configurações'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Configurações'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Avisos'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Receber avisos do casal'), findsOneWidget);
    expect(find.text('Nova despesa'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Avisar o limite da categoria'),
      200,
    );
    expect(find.text('Avisar o limite da categoria'), findsOneWidget);
  });

  testWidgets('abre com a aparência guardada', (tester) async {
    themeStore.mode = ThemeMode.dark;
    await pumpApp(tester);

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('mostra o erro de credenciais', (tester) async {
    api.on(
      login,
      (_) => (
        401,
        problem(401, 'INVALID_CREDENTIALS', 'E-mail ou senha incorretos.'),
      ),
    );
    await pumpApp(tester);

    await tester.enterText(field('E-mail'), 'gildo@example.com');
    await tester.enterText(field('Senha'), 'errada');
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('E-mail ou senha incorretos.'), findsOneWidget);
  });

  testWidgets('cria a conta e cai direto no app', (tester) async {
    api.on(register, (_) => (201, userJson(emailVerified: false)));
    api.on(
      login,
      (_) => (200, tokensJson(user: userJson(emailVerified: false))),
    );
    await pumpApp(tester);

    await tester.tap(find.text('Não tem conta? Criar conta'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Nome'), 'Gildo Cordeiro');
    await tester.enterText(field('E-mail'), 'gildo@example.com');
    await tester.enterText(field('Senha'), 'segredo123');
    await tester.tap(find.widgetWithText(FilledButton, 'Criar conta'));
    await tester.pumpAndSettle();

    expect(api.requestsTo(register).single.data, {
      'name': 'Gildo Cordeiro',
      'email': 'gildo@example.com',
      'password': 'segredo123',
    });
    expect(find.text('Olá, Gildo'), findsOneWidget);
    expect(find.text('Criar conta'), findsNothing);
  });

  testWidgets('sem rede ao abrir oferece tentar de novo', (tester) async {
    store.token = 'refresh-0';
    api.offline(refresh);
    await pumpApp(tester);

    expect(find.textContaining('Sem conexão'), findsOneWidget);

    api.on(refresh, (_) => (200, tokensJson()));
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Gildo'), findsOneWidget);
  });

  testWidgets('sem rede ao abrir permite entrar com outra conta', (
    tester,
  ) async {
    store.token = 'refresh-0';
    api.offline(refresh);
    api.offline(logout);
    await pumpApp(tester);

    await tester.tap(find.text('Entrar com outra conta'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
    expect(store.token, isNull);
  });
}
