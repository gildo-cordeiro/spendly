import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/home/home_shell.dart';
import 'package:spendly/core/app_lock/app_lock_store.dart';
import 'package:spendly/features/app_lock/app_lock_cubit.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/app/theme/theme_mode_cubit.dart';
import 'package:spendly/core/date/reference_month.dart';
import 'package:spendly/core/auth/auth_repository.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/core/shared_account/shared_account_repository.dart';
import 'package:spendly/features/shared_account/profile_cubit.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../support/fake_api.dart';

final verifiedUser = User(
  (b) => b
    ..id = '6f1c9a52-1d2b-4b7e-9f1e-0a6c2c1d3e4f'
    ..name = 'Gildo Cordeiro'
    ..email = 'gildo@example.com'
    ..emailVerified = true,
);

late ExpenseRepository expenses;
late AuthRepository auth;
late FakeApi api;

late MemoryAppLockStore lockStore;
late FakeDeviceAuthenticator lockAuthenticator;

extension on WidgetTester {
  Future<void> pumpShell({VoidCallback? onSignOut}) async {
    await pumpWidget(
      RepositoryProvider.value(
        value: expenses,
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => ThemeModeCubit(MemoryThemeModeStore())),
            BlocProvider(
              create: (_) => AppLockCubit(
                store: lockStore,
                authenticator: lockAuthenticator,
                screenProtection: FakeScreenProtection(),
              ),
            ),
            BlocProvider(
              create: (_) =>
                  ProfileCubit(SharedAccountRepository(auth), expenses)..load(),
            ),
          ],
          child: MaterialApp(
            theme: SpendlyTheme.light(),
            home: HomeShell(
              initialMonth: const ReferenceMonth(2026, 12),
              user: verifiedUser,
              onSignOut: onSignOut ?? () {},
            ),
          ),
        ),
      ),
    );
    await pumpAndSettle();
  }

  Future<void> tapTab(String label) async {
    await tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await pumpAndSettle();
  }
}

Finder appBarTitle(String title) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(title));

void main() {
  setUp(() async {
    lockStore = MemoryAppLockStore();
    lockAuthenticator = FakeDeviceAuthenticator(supported: false);
    api = FakeApi()
      ..on('GET /v1/expenses', (_) => (200, <Object>[]))
      ..on('GET /v1/expenses/daily', (_) => (200, <Object>[]))
      ..on('GET /v1/categories', (_) => (200, [categoryJson()]))
      ..on('GET /v1/categories/spending', (_) => (200, <Object>[]))
      ..on(
        'GET /v1/summaries/2026-12',
        (_) => (200, summaryJson(totalCents: 0, paidCents: 0, pendingCents: 0)),
      )
      ..on(
        'GET /v1/summaries/2027-01',
        (_) => (
          200,
          summaryJson(
            month: '2027-01',
            totalCents: 0,
            paidCents: 0,
            pendingCents: 0,
          ),
        ),
      );
    auth = await signedInRepository(api);
    expenses = ExpenseRepository(auth);
  });

  testWidgets('convite da trava aparece uma vez e "Agora não" encerra', (
    tester,
  ) async {
    lockAuthenticator.supported = true;

    await tester.pumpShell();

    expect(find.text('Proteger o Spendly com a digital?'), findsOneWidget);

    await tester.ensureVisible(find.text('Agora não'));
    await tester.tap(find.text('Agora não'));
    await tester.pumpAndSettle();

    expect(find.text('Proteger o Spendly com a digital?'), findsNothing);
    expect(lockStore.invited, isTrue);
    expect(lockStore.settings.enabled, isFalse);

    await tester.pumpShell();
    expect(find.text('Proteger o Spendly com a digital?'), findsNothing);
  });

  testWidgets('convite da trava: Ativar confirma no aparelho e liga', (
    tester,
  ) async {
    lockAuthenticator.supported = true;

    await tester.pumpShell();
    await tester.ensureVisible(find.text('Ativar'));
    await tester.tap(find.text('Ativar'));
    await tester.pumpAndSettle();

    expect(lockStore.settings.enabled, isTrue);
    expect(lockAuthenticator.attempts, 1);
  });

  testWidgets(
    'tem quatro abas, com Resumo selecionado e Planejamento por último',
    (tester) async {
      await tester.pumpShell();

      final labels = tester
          .widgetList<NavigationDestination>(find.byType(NavigationDestination))
          .map((destination) => destination.label);
      expect(labels, ['Tarefas', 'Resumo', 'Planilha', 'Planejamento']);

      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, HomeDestination.summary.index);
      expect(appBarTitle('Resumo'), findsOneWidget);
    },
  );

  testWidgets('troca de tela ao tocar nas abas', (tester) async {
    await tester.pumpShell();

    await tester.tapTab('Tarefas');
    expect(appBarTitle('Tarefas'), findsOneWidget);

    await tester.tapTab('Planilha');
    expect(appBarTitle('Planilha'), findsOneWidget);

    await tester.tapTab('Resumo');
    expect(appBarTitle('Resumo'), findsOneWidget);
  });

  testWidgets('em Tarefas esconde o seletor de mês', (tester) async {
    await tester.pumpShell();
    expect(find.byTooltip('Próximo mês'), findsOneWidget);

    await tester.tapTab('Tarefas');
    expect(find.byTooltip('Próximo mês'), findsNothing);
    expect(find.textContaining('Nenhuma despesa para hoje'), findsOneWidget);
  });

  testWidgets('leva o mês escolhido para as telas', (tester) async {
    tester.view
      ..physicalSize = const Size(800, 4000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpShell();

    await tester.tap(find.byTooltip('Próximo mês'));
    await tester.pumpAndSettle();
    expect(find.text('jan. 2027'), findsOneWidget);

    await tester.tapTab('Planilha');
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Nenhuma despesa em Janeiro de 2027'),
      findsWidgets,
    );
  });

  testWidgets('mostra o primeiro nome no topo e sai pela conta', (
    tester,
  ) async {
    var signedOut = false;
    await tester.pumpShell(onSignOut: () => signedOut = true);

    expect(find.text('Olá, Gildo'), findsOneWidget);

    await tester.tap(find.byTooltip('Conta de Gildo Cordeiro'));
    await tester.pumpAndSettle();
    expect(find.text('gildo@example.com'), findsOneWidget);

    await tester.ensureVisible(find.text('Sair'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    expect(signedOut, isTrue);
  });

  testWidgets('abre as categorias pela conta, no mês escolhido', (
    tester,
  ) async {
    await tester.pumpShell();
    await tester.tap(find.byTooltip('Próximo mês'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Conta de Gildo Cordeiro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Categorias'));
    await tester.pumpAndSettle();

    expect(appBarTitle('Categorias'), findsOneWidget);
    expect(find.text('Gasto em Janeiro de 2027'), findsOneWidget);
  });

  testWidgets('agrupa mascote e lembretes em Configurações', (tester) async {
    await tester.pumpShell();
    await tester.tap(find.byTooltip('Conta de Gildo Cordeiro'));
    await tester.pumpAndSettle();
    expect(find.text('Lembretes'), findsNothing);
    expect(find.text('Meu mascote'), findsNothing);

    await tester.ensureVisible(find.text('Configurações'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Configurações'));
    await tester.pumpAndSettle();

    expect(appBarTitle('Configurações'), findsOneWidget);
    expect(find.text('Aparência'), findsWidgets);
    expect(find.text('Meu mascote'), findsOneWidget);
    expect(find.text('Lembretes'), findsOneWidget);
  });

  testWidgets('não estoura o layout numa tela de 320dp', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpShell();
    for (final destination in HomeDestination.values) {
      await tester.tapTab(destination.label);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Casal sem conta mostra o convite e não troca o perfil da API', (
    tester,
  ) async {
    await tester.pumpShell();

    await tester.tap(find.text('Casal'));
    await tester.pumpAndSettle();

    expect(find.text('Crie o perfil do casal'), findsOneWidget);
    expect(find.text('Convidar por e-mail'), findsOneWidget);
    expect(find.text('Tenho um convite'), findsOneWidget);
    expect(expenses.profile, 'PERSONAL');
  });

  testWidgets('Casal com conta manda profile=COUPLE nas consultas', (
    tester,
  ) async {
    api.on(
      'GET /v1/shared-account',
      (_) => (
        200,
        {
          'id': 'a0000000-0000-4000-8000-000000000001',
          'name': 'Casa',
          'createdAt': '2026-12-20T10:00:00Z',
          'members': [
            {
              'userId': '6f1c9a52-1d2b-4b7e-9f1e-0a6c2c1d3e4f',
              'name': 'Gildo Cordeiro',
              'joinedAt': '2026-12-20T10:00:00Z',
            },
          ],
        },
      ),
    );
    await tester.pumpShell();

    await tester.tap(find.text('Casal'));
    await tester.pumpAndSettle();

    expect(find.text('Crie o perfil do casal'), findsNothing);
    expect(expenses.profile, 'COUPLE');
    expect(
      api
          .requestsTo('GET /v1/summaries/2026-12')
          .any((request) => request.queryParameters['profile'] == 'COUPLE'),
      isTrue,
    );
  });
}
