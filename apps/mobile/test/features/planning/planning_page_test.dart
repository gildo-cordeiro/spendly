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
    api
      ..on('GET /v1/incomes', (_) => (200, <Object?>[]))
      ..on('GET /v1/plans/2026-12', (_) => (200, planWithoutIncomeJson()));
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

  Future<void> openAdjust(WidgetTester tester) async {
    await tester.tap(find.text('Ajustar percentuais'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'mostra a previsão do saldo do fim do mês com o que ainda vence',
    (tester) async {
      api.on(
        'GET /v1/summaries/2026-12',
        (_) => (
          200,
          summaryJson(
            forecast: {
              'incomeCents': 100000,
              'transfersCents': 0,
              'spentCents': 80000,
              'upcomingInstallmentsCents': 20000,
              'upcomingFixedCents': 10000,
              'balanceCents': -10000,
              'upcomingTotalCents': 10000,
              'dailyTotals': [
                {'date': '2026-12-28', 'totalCents': 10000},
              ],
              'shares': {
                'spentBasisPoints': 6667,
                'upcomingInstallmentsBasisPoints': 1667,
                'upcomingFixedBasisPoints': 833,
                'transfersBasisPoints': 0,
                'balanceBasisPoints': 833,
              },
              'upcoming': [
                {
                  'expenseId': 'e0000000-0000-4000-8000-000000000001',
                  'description': 'Aluguel',
                  'category': categoryJson(),
                  'amountCents': 10000,
                  'dueDate': '2026-12-28',
                  'fixed': true,
                },
              ],
            },
          ),
        ),
      );

      await pumpPage(tester);

      expect(find.text('Previsão do mês'), findsOneWidget);
      expect(find.text('-R\$ 100,00'), findsOneWidget);
      expect(find.textContaining('Previsto faltar R\$ 100,00'), findsOneWidget);
      expect(find.text('28/12 Aluguel (fixa)'), findsOneWidget);
    },
  );

  testWidgets('sem o resumo, a previsão some e o planejamento continua', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('Previsão do mês'), findsNothing);
    expect(find.text('Método 50/30/20'), findsOneWidget);
  });

  testWidgets('mostra renda e teto vindos da API e salva o 50/30/20 padrão', (
    tester,
  ) async {
    api
      ..on('GET /v1/plans/2026-12', (_) => (200, planJson()))
      ..on('PUT /v1/plans/2026-12', (_) => (200, planJson()));

    await pumpPage(tester);
    expect(find.text('Planejamento de Dezembro de 2026'), findsOneWidget);
    expect(find.text('Renda do mês'), findsOneWidget);
    expect(find.text('soma das receitas'), findsOneWidget);
    expect(find.text('R\$ 5.000,00'), findsOneWidget);
    expect(find.text('Teto de gastos'), findsOneWidget);
    expect(find.text('R\$ 4.000,00'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Renda do mês'), findsNothing);
    expect(find.text('Salvar planejamento'), findsNothing);

    await openAdjust(tester);
    await tester.tap(find.text('Salvar planejamento'));
    await tester.pumpAndSettle();

    expect(api.requestsTo('PUT /v1/plans/2026-12').single.data, {
      'needsBasisPoints': 5000,
      'wantsBasisPoints': 3000,
      'savingsBasisPoints': 2000,
    });
    expect(find.text('Planejamento salvo.'), findsOneWidget);
  });

  testWidgets('percentuais editados vão para a API em pontos-base', (
    tester,
  ) async {
    api.on('PUT /v1/plans/2026-12', (_) => (200, planJson()));

    await pumpPage(tester);
    await openAdjust(tester);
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
      'needsBasisPoints': 6000,
      'wantsBasisPoints': 2550,
      'savingsBasisPoints': 1450,
    });
  });

  testWidgets('repete o planejamento do mês anterior e restaura o padrão', (
    tester,
  ) async {
    api
      ..on('POST /v1/plans/2026-12/repeat-previous', (_) => (200, planJson()))
      ..on('PUT /v1/plans/2026-12', (_) => (200, planJson()));

    await pumpPage(tester);
    await openAdjust(tester);
    await tester.tap(find.text('Repetir do mês anterior'));
    await tester.pumpAndSettle();
    expect(
      api.requestsTo('POST /v1/plans/2026-12/repeat-previous'),
      hasLength(1),
    );

    await openAdjust(tester);
    await tester.tap(find.text('Restaurar 50/30/20'));
    await tester.pumpAndSettle();
    expect(api.requestsTo('PUT /v1/plans/2026-12').single.data, isEmpty);
  });

  testWidgets('lista as receitas do mês e abre uma para editar', (
    tester,
  ) async {
    api
      ..on('GET /v1/incomes', (_) => (200, [incomeJson()]))
      ..on('GET /v1/categories', (_) => (200, [categoryJson()]));

    await pumpPage(tester);
    expect(find.text('Salário'), findsOneWidget);
    expect(find.text('R\$ 5.000,00'), findsOneWidget);

    await tester.tap(find.text('Salário'));
    await tester.pumpAndSettle();

    expect(find.text('Editar receita'), findsOneWidget);
    expect(find.text('Receita fixa'), findsOneWidget);
  });

  testWidgets('sem receitas orienta a usar o botão +', (tester) async {
    await pumpPage(tester);

    expect(find.textContaining('Nenhuma receita em'), findsOneWidget);
    expect(find.text('Controlar receitas'), findsNothing);
  });

  testWidgets('mostra o uso de cada grupo e o que está sem classificação', (
    tester,
  ) async {
    api.on(
      'GET /v1/plans/2026-12',
      (_) => (200, planJson(unclassifiedCents: 12000)),
    );

    await pumpPage(tester);

    expect(find.text('Necessidades'), findsOneWidget);
    expect(find.text('110% usado'), findsOneWidget);
    expect(find.text('Sem classificação: R\$ 120,00'), findsOneWidget);
    final bars = tester.widgetList<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bars.map((bar) => bar.value), everyElement(inInclusiveRange(0, 1)));
  });

  testWidgets('renda e teto têm a mesma altura mesmo com texto quebrado', (
    tester,
  ) async {
    api.on('GET /v1/plans/2026-12', (_) => (200, planJson()));
    await pumpPage(tester);
    await tester.binding.setSurfaceSize(const Size(360, 2400));
    await tester.pumpAndSettle();

    Size tile(String label) => tester.getSize(
      find
          .ancestor(of: find.text(label), matching: find.byType(DecoratedBox))
          .first,
    );

    expect(tile('Renda do mês').height, tile('Teto de gastos').height);
  });
}
