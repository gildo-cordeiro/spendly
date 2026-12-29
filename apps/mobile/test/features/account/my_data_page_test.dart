import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/auth/auth_repository.dart';
import 'package:spendly/features/account/my_data_page.dart';
import 'package:spendly/features/auth/session_cubit.dart';

import '../../support/fake_api.dart';

const accountRoute = 'GET /v1/account';
const renameRoute = 'PATCH /v1/account';
const passwordRoute = 'PUT /v1/account/password';

void main() {
  late FakeApi api;
  late AuthRepository repository;
  late SessionCubit session;

  setUp(() async {
    api = FakeApi();
    repository = await signedInRepository(api);
    session = SessionCubit(repository);
    api.on(accountRoute, (_) => (200, userJson()));
    await repository.reloadAccount();
  });

  tearDown(() => session.close());

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: BlocProvider.value(
          value: session,
          child: MaterialApp(
            theme: SpendlyTheme.light(),
            home: const MyDataPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mostra nome, e-mail verificado e senha oculta', (tester) async {
    await pumpPage(tester);

    expect(find.text('Gildo Cordeiro'), findsOneWidget);
    expect(find.text('gildo@example.com · verificado'), findsOneWidget);
    expect(find.text('••••••••••'), findsOneWidget);
  });

  testWidgets('edita o nome e mostra o novo nome', (tester) async {
    api.on(renameRoute, (_) => (200, userJson(name: 'Gildo C.')));
    await pumpPage(tester);

    await tester.tap(find.text('Nome'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Gildo C.');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(api.requestsTo(renameRoute).single.data, {'name': 'Gildo C.'});
    expect(find.text('Nome salvo.'), findsOneWidget);
    expect(find.text('Gildo C.'), findsOneWidget);
  });

  testWidgets('senha atual errada mostra o erro e não fecha a folha', (
    tester,
  ) async {
    api.on(
      passwordRoute,
      (_) => (
        400,
        problem(400, 'INVALID_CURRENT_PASSWORD', 'A senha atual não confere.'),
      ),
    );
    await pumpPage(tester);

    await tester.tap(find.text('Senha'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'errada-123');
    await tester.enterText(fields.at(1), 'nova-senha-1');
    await tester.enterText(fields.at(2), 'nova-senha-1');
    await tester.tap(find.text('Salvar senha'));
    await tester.pumpAndSettle();

    expect(find.text('A senha atual não confere.'), findsOneWidget);
    expect(find.text('Trocar senha'), findsOneWidget);
  });

  testWidgets('troca a senha, fecha a folha e avisa', (tester) async {
    api.on(passwordRoute, (_) => (204, null));
    await pumpPage(tester);

    await tester.tap(find.text('Senha'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'atual-123');
    await tester.enterText(fields.at(1), 'nova-senha-1');
    await tester.enterText(fields.at(2), 'nova-senha-1');
    await tester.tap(find.text('Salvar senha'));
    await tester.pumpAndSettle();

    expect(api.requestsTo(passwordRoute).single.data, {
      'currentPassword': 'atual-123',
      'newPassword': 'nova-senha-1',
    });
    expect(find.text('Senha trocada.'), findsOneWidget);
    expect(find.text('Trocar senha'), findsNothing);
  });

  testWidgets('não envia quando a confirmação é diferente', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Senha'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'atual-123');
    await tester.enterText(fields.at(1), 'nova-senha-1');
    await tester.enterText(fields.at(2), 'outra-coisa');
    await tester.tap(find.text('Salvar senha'));
    await tester.pumpAndSettle();

    expect(find.text('As senhas não são iguais.'), findsOneWidget);
    expect(api.requestsTo(passwordRoute), isEmpty);
  });
}
