import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/recurring/recurring_page.dart';

import '../../support/fake_api.dart';

const list = 'GET /v1/recurring-expenses';
const itemId = 'r0000000-0000-4000-8000-000000000001';

Map<String, Object?> recurringJson({bool active = true}) => {
  'id': itemId,
  'description': 'Aluguel',
  'amountCents': 150000,
  'category': categoryJson(),
  'dayOfMonth': 5,
  'active': active,
  'createdAt': '2026-12-01T10:00:00Z',
};

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi()
      ..on(list, (_) => (200, [recurringJson()]))
      ..on(
        'POST /v1/recurring-expenses/$itemId/deactivate',
        (_) => (200, recurringJson(active: false)),
      );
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
          home: const RecurringPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lista as despesas fixas da API', (tester) async {
    await pumpPage(tester);

    expect(find.text('Aluguel'), findsOneWidget);
    expect(find.text('Alimentação · todo dia 5'), findsOneWidget);
    expect(find.text('R\$ 1.500,00'), findsOneWidget);
    expect(
      api.requestsTo(list).single.queryParameters['includeInactive'],
      true,
    );
  });

  testWidgets('sem despesas fixas convida a cadastrar', (tester) async {
    api.on(list, (_) => (200, <Object>[]));

    await pumpPage(tester);

    expect(find.textContaining('Nenhuma despesa fixa ainda'), findsOneWidget);
  });

  testWidgets('desativa uma despesa fixa', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.byTooltip('Desativar'));
    await tester.pumpAndSettle();

    expect(
      api.requestsTo('POST /v1/recurring-expenses/$itemId/deactivate'),
      hasLength(1),
    );
    expect(find.text('Despesa fixa desativada.'), findsOneWidget);
  });
}
