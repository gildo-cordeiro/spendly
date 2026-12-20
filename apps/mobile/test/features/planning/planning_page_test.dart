import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/date/reference_month.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/planning/planning_page.dart';

import '../../support/fake_api.dart';

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
    api.on(
      'GET /v1/account/preferences',
      (_) => (200, {'incomeTrackingEnabled': false}),
    );
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          home: PlanningPage(
            month: const ReferenceMonth(2026, 12),
            now: () => DateTime(2026, 12, 14, 9),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('define renda com 50/30/20 padrão e salva pela API', (
    tester,
  ) async {
    api.on('PUT /v1/plans/2026-12', (_) => (200, planJson()));

    await pumpPage(tester);
    expect(find.text('Planejamento de Dezembro de 2026'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Salvar planejamento'),
          )
          .onPressed,
      isNull,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Renda do mês'),
      '500000',
    );
    await tester.pump();
    await tester.tap(find.text('Salvar planejamento'));
    await tester.pumpAndSettle();

    expect(api.requestsTo('PUT /v1/plans/2026-12').single.data, {
      'incomeCents': 500000,
      'needsBasisPoints': 5000,
      'wantsBasisPoints': 3000,
      'savingsBasisPoints': 2000,
    });
    expect(find.text('Planejamento salvo.'), findsOneWidget);
  });

  testWidgets('percentuais editados vão para a API em pontos-base', (
    tester,
  ) async {
    api
      ..on('GET /v1/plans/2026-12', (_) => (200, planJson()))
      ..on('PUT /v1/plans/2026-12', (_) => (200, planJson()));

    await pumpPage(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Necessidades'),
      '60',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Desejos'),
      '25,5',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Poupança'),
      '14,5',
    );
    await tester.tap(find.text('Salvar planejamento'));
    await tester.pumpAndSettle();

    expect(api.requestsTo('PUT /v1/plans/2026-12').single.data, {
      'incomeCents': 500000,
      'needsBasisPoints': 6000,
      'wantsBasisPoints': 2550,
      'savingsBasisPoints': 1450,
    });
  });

  testWidgets('salva o orçamento e repete o do mês anterior', (tester) async {
    api
      ..on('PUT /v1/budgets/2026-12', (_) => (200, budgetJson()))
      ..on(
        'POST /v1/budgets/2026-12/repeat-previous',
        (_) => (200, budgetJson()),
      );

    await pumpPage(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Orçamento'),
      '400000',
    );
    await tester.pump();
    await tester.tap(find.text('Salvar orçamento'));
    await tester.pumpAndSettle();
    expect(api.requestsTo('PUT /v1/budgets/2026-12').single.data, {
      'amountCents': 400000,
    });

    await tester.tap(find.text('Repetir do mês anterior').first);
    await tester.pumpAndSettle();
    expect(
      api.requestsTo('POST /v1/budgets/2026-12/repeat-previous'),
      hasLength(1),
    );
  });

  testWidgets('com o controle ligado lista e cadastra receitas', (
    tester,
  ) async {
    api
      ..on(
        'GET /v1/account/preferences',
        (_) => (200, {'incomeTrackingEnabled': true}),
      )
      ..on('GET /v1/incomes', (_) => (200, [incomeJson()]))
      ..on(
        'POST /v1/incomes',
        (_) => (201, incomeJson(id: 'i2', description: 'Freela')),
      );

    await pumpPage(tester);
    expect(find.text('Salário'), findsOneWidget);
    expect(find.text('R\$ 5.000,00'), findsOneWidget);

    await tester.tap(find.text('Nova receita'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Descrição'),
      'Freela',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Valor'), '80000');
    await tester.pump();
    await tester.tap(find.text('Salvar receita'));
    await tester.pumpAndSettle();

    expect(api.requestsTo('POST /v1/incomes').single.data, {
      'description': 'Freela',
      'amountCents': 80000,
      'date': '2026-12-14',
      'referenceMonth': '2026-12',
    });
  });

  testWidgets('sem o controle de receitas não mostra a lista', (tester) async {
    await pumpPage(tester);

    expect(find.text('Controlar receitas'), findsOneWidget);
    expect(find.text('Nova receita'), findsNothing);
  });
}
