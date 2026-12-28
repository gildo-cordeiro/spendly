import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/settings/salary_days_page.dart';

import '../../support/fake_api.dart';

const route = 'GET /v1/salary-days';

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
  });

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          home: const SalaryDaysPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mostra os dias, a sugestão e salva um dia novo', (tester) async {
    api
      ..on(
        route,
        (_) => (
          200,
          {
            'days': [15, 30],
            'suggestions': [
              {
                'description': 'Salário Jenny',
                'amountCents': 70000,
                'day': 5,
                'used': false,
              },
            ],
          },
        ),
      )
      ..on(
        'PUT /v1/salary-days',
        (_) => (200, {'days': <int>[], 'suggestions': <Object>[]}),
      );

    await pumpPage(tester);

    expect(find.text('Dia 15'), findsOneWidget);
    expect(find.text('Dia 30'), findsOneWidget);
    expect(find.text('Salário Jenny'), findsOneWidget);
    expect(api.requestsTo('PUT /v1/salary-days'), isEmpty);

    await tester.tap(find.text('Alterar dias'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '5');
    await tester.pump();
    await tester.tap(find.text('Adicionar'));
    await tester.pump();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    final saved = api.requestsTo('PUT /v1/salary-days').single;
    expect((saved.data as Map)['days'], [5, 15, 30]);
  });
}
