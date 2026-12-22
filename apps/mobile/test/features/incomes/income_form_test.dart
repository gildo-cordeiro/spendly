import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/app/ui/ui.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/incomes/income_form_page.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../support/fake_api.dart';

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
  });

  Future<void> pumpForm(WidgetTester tester, {Income? income}) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          home: IncomeFormPage(
            initialDate: Date(2026, 12, 14),
            income: income,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lança uma receita fixa com categoria de receita', (
    tester,
  ) async {
    api
      ..on(
        'GET /v1/categories',
        (_) => (200, [categoryJson(name: 'Salário', kind: 'INCOME')]),
      )
      ..on('POST /v1/incomes', (_) => (201, incomeJson()));

    await pumpForm(tester);
    expect(
      api.requestsTo('GET /v1/categories').single.queryParameters['kind'],
      'INCOME',
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Descrição'),
      'Salário',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Valor'), '500000');
    await tester.tap(find.text('Categoria'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salário').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.tap(find.text('Salvar receita'));
    await tester.pumpAndSettle();

    final sent = api.requestsTo('POST /v1/incomes').single.data as Map;
    expect(sent['description'], 'Salário');
    expect(sent['amountCents'], 500000);
    expect(sent['categoryId'], 'c0000000-0000-4000-8000-000000000001');
    expect(sent['recurring'], true);
  });

  Future<void> editFixedIncome(WidgetTester tester, String choice) async {
    api
      ..on(
        'GET /v1/categories',
        (_) => (200, [categoryJson(name: 'Salário', kind: 'INCOME')]),
      )
      ..on('PUT /v1/incomes/i', (_) => (200, incomeJson(recurring: true)));
    final income = standardSerializers.deserializeWith(
      Income.serializer,
      incomeJson(id: 'i', recurring: true),
    )!;

    await pumpForm(tester, income: income);
    await tester.tap(find.text('Categoria'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salário').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar receita'));
    await tester.pumpAndSettle();
    expect(find.text('Só esta'), findsOneWidget);
    await tester.tap(find.text(choice));
    await tester.pumpAndSettle();
  }

  testWidgets('editar receita fixa pergunta e manda só esta', (tester) async {
    await editFixedIncome(tester, 'Só esta');

    final sent = api.requestsTo('PUT /v1/incomes/i').single.data as Map;
    expect(sent['recurring'], true);
    expect(sent['recurringScope'], 'THIS');
  });

  testWidgets('editar receita fixa manda esta e as seguintes', (tester) async {
    await editFixedIncome(tester, 'Esta e as seguintes');

    final sent = api.requestsTo('PUT /v1/incomes/i').single.data as Map;
    expect(sent['recurringScope'], 'THIS_AND_FOLLOWING');
  });

  testWidgets('o botão + abre as opções de despesa e receita', (tester) async {
    var expense = 0;
    var income = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: SpendlyTheme.light(),
        home: Scaffold(
          floatingActionButton: AddEntryButton(
            onExpense: () => expense++,
            onIncome: () => income++,
          ),
        ),
      ),
    );

    expect(find.text('Despesa'), findsNothing);
    await tester.tap(find.byTooltip('Adicionar'));
    await tester.pumpAndSettle();
    expect(find.text('Despesa'), findsOneWidget);
    expect(find.text('Receita'), findsOneWidget);

    await tester.tap(find.text('Receita'));
    await tester.pumpAndSettle();
    expect(income, 1);
    expect(expense, 0);
    expect(find.text('Receita'), findsNothing);
  });
}
