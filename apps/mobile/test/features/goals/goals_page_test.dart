import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/goals/goals_page.dart';

import '../../support/fake_api.dart';

const list = 'GET /v1/goals';
const goalId = 'a0000000-0000-4000-8000-000000000001';
const detail = 'GET /v1/goals/$goalId';

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi()
      ..on(
        list,
        (_) => (
          200,
          [
            goalJson(),
            goalJson(
              id: 'a0000000-0000-4000-8000-000000000002',
              name: 'Reserva antiga',
              targetCents: 50000,
              savedCents: 10000,
              progressBasisPoints: 2000,
              archived: true,
            ),
          ],
        ),
      )
      ..on(detail, (_) => (200, goalDetailJson()));
    repository = ExpenseRepository(await signedInRepository(api));
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const GoalsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mostra o progresso da API e separa as arquivadas', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('Viagem'), findsOneWidget);
    expect(find.text('R\$ 250,00 de R\$ 1.000,00 (25%)'), findsOneWidget);
    expect(find.text('Faltam R\$ 750,00'), findsOneWidget);
    expect(find.text('Arquivadas'), findsOneWidget);
    expect(find.text('Reserva antiga'), findsOneWidget);
    expect(
      api.requestsTo(list).single.queryParameters['includeArchived'],
      true,
    );
  });

  testWidgets('sem metas convida a criar a primeira', (tester) async {
    api.on(list, (_) => (200, <Object?>[]));
    await pumpPage(tester);

    expect(
      find.text('Nenhuma meta ainda. Que tal criar a primeira?'),
      findsOneWidget,
    );
  });

  testWidgets('cria uma meta em centavos e recarrega a lista', (tester) async {
    api.on('POST /v1/goals', (_) => (201, goalDetailJson()));
    await pumpPage(tester);

    await tester.tap(find.text('Nova meta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Casa');
    await tester.enterText(find.byType(TextFormField).at(1), '500000');
    await tester.tap(find.text('Salvar meta'));
    await tester.pumpAndSettle();

    final body = api.requestsTo('POST /v1/goals').single.data;
    expect(body, containsPair('name', 'Casa'));
    expect(body, containsPair('targetCents', 500000));
    expect(find.text('Meta criada.'), findsOneWidget);
    expect(api.requestsTo(list), hasLength(2));
  });

  testWidgets('abre a meta e registra um aporte', (tester) async {
    api.on(
      'POST /v1/goals/$goalId/contributions',
      (_) => (201, goalDetailJson()),
    );
    await pumpPage(tester);

    await tester.tap(find.text('Viagem'));
    await tester.pumpAndSettle();
    expect(find.text('Aportes'), findsOneWidget);
    expect(find.textContaining('Gildo Cordeiro'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '5000');
    await tester.pump();
    await tester.tap(find.text('Registrar aporte'));
    await tester.pumpAndSettle();

    final body = api
        .requestsTo('POST /v1/goals/$goalId/contributions')
        .single
        .data;
    expect(body, containsPair('amountCents', 5000));
    expect(find.text('Aporte registrado.'), findsOneWidget);
  });

  testWidgets('remove um aporte', (tester) async {
    const contributionId = 'b0000000-0000-4000-8000-000000000001';
    api.on(
      'DELETE /v1/goals/$goalId/contributions/$contributionId',
      (_) => (200, goalDetailJson(contributions: [])),
    );
    await pumpPage(tester);

    await tester.tap(find.text('Viagem'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remover aporte de R\$ 250,00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remover'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhum aporte ainda.'), findsOneWidget);
  });

  testWidgets('mostra o erro quando a lista não carrega', (tester) async {
    api.offline(list);
    await pumpPage(tester);

    expect(find.textContaining('Sem conexão'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsOneWidget);
  });
}
