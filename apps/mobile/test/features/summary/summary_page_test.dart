import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_colors.dart';
import 'package:spendly/app/theme/spendly_palette.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/date/reference_month.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/summary/summary_page.dart';

import '../../support/fake_api.dart';

const summary = 'GET /v1/summaries/2026-12';

Finder semanticsLabel(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
  });

  Future<void> pumpSummary(WidgetTester tester, {ThemeData? theme}) async {
    tester.view
      ..physicalSize = const Size(800, 4000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: theme ?? SpendlyTheme.light(),
          home: SummaryPage(
            month: const ReferenceMonth(2026, 12),
            now: () => DateTime(2026, 12, 14, 9),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('no modo escuro usa a paleta escura', (tester) async {
    api.on(summary, (_) => (200, summaryJson()));

    await pumpSummary(tester, theme: SpendlyTheme.dark());

    expect(tester.takeException(), isNull);
    final context = tester.element(find.text('DESPESAS'));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(context.palette, SpendlyPalette.dark);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(
      scaffold.backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      SpendlyDarkColors.background,
    );
  });

  testWidgets('mostra o carregamento antes da resposta', (tester) async {
    api.on(summary, (_) async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      return (200, summaryJson());
    });

    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          home: const SummaryPage(month: ReferenceMonth(2026, 12)),
        ),
      ),
    );
    await tester.pump();

    expect(find.bySemanticsLabel('Carregando resumo'), findsOneWidget);
    expect(find.text('DESPESAS'), findsNothing);

    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    expect(find.text('DESPESAS'), findsOneWidget);
  });

  testWidgets('sem rede mostra o erro e tenta de novo', (tester) async {
    api.offline(summary);

    await pumpSummary(tester);
    expect(find.text('Tentar de novo'), findsOneWidget);

    api.on(summary, (_) => (200, summaryJson()));
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();

    expect(find.text('Tentar de novo'), findsNothing);
    expect(find.text('R\$ 429,90'), findsWidgets);
  });

  testWidgets('mostra o teto de gastos e as receitas da API', (tester) async {
    api
      ..on(
        summary,
        (_) => (
          200,
          summaryJson(
            incomeCents: 500000,
            availableBalanceCents: 457010,
            budget: budgetStatusJson(),
          ),
        ),
      )
      ..on('GET /v1/plans/2026-12', (_) => (200, planJson()));

    await pumpSummary(tester);

    expect(find.text('TETO DE GASTOS'), findsOneWidget);
    expect(find.text('Controlado'), findsOneWidget);
    expect(find.text('R\$ 2.350,00 restantes'), findsOneWidget);
    expect(find.text('41,25% do teto'), findsOneWidget);
    expect(find.text('Saldo do mês'), findsOneWidget);
    expect(find.text('R\$ 4.570,10'), findsOneWidget);
    expect(find.text('Sobraram R\$ 4.570,10 no mês'), findsOneWidget);
    expect(find.text('RECEITAS'), findsOneWidget);
    expect(find.text('R\$ 5.000,00'), findsOneWidget);
  });

  testWidgets(
    'com o saldo da conta informado troca o saldo do mês por "posso gastar"',
    (tester) async {
      api
        ..on(
          summary,
          (_) => (
            200,
            summaryJson(
              incomeCents: 500000,
              availableBalanceCents: 457010,
              budget: budgetStatusJson(),
              spendable: {
                'spendableCents': 143672,
                'accountBalanceCents': 324600,
                'until': '2027-01-14',
                'payableCents': 180928,
                'payables': [
                  {
                    'expenseId': 'e-1',
                    'description': 'Aluguel',
                    'amountCents': 110200,
                    'dueDate': '2027-01-05',
                  },
                ],
                'savingsMissingCents': 0,
                'pendingReceipts': <Object>[],
              },
            ),
          ),
        )
        ..on('GET /v1/plans/2026-12', (_) => (200, planJson()));

      await pumpSummary(tester);

      expect(find.text('Posso gastar'), findsOneWidget);
      expect(find.text('R\$ 1.436,72'), findsOneWidget);
      expect(find.text('até 14/01'), findsOneWidget);
      expect(find.text('Saldo do mês'), findsNothing);

      await tester.tap(find.text('Ver a conta'));
      await tester.pumpAndSettle();

      expect(find.text('Quanto posso gastar'), findsOneWidget);
      expect(find.text('Saldo na conta'), findsOneWidget);
      expect(find.text('R\$ 3.246,00'), findsOneWidget);
      expect(find.text('Aluguel · 05/01'), findsOneWidget);
      expect(find.text('− R\$ 1.102,00'), findsOneWidget);
    },
  );

  testWidgets('sem ponto de partida o Casal é convidado a informar o saldo', (
    tester,
  ) async {
    api
      ..on(
        summary,
        (_) => (
          200,
          summaryJson(
            incomeCents: 500000,
            availableBalanceCents: 457010,
            budget: budgetStatusJson(),
            spendableSetupPending: true,
          ),
        ),
      )
      ..on('GET /v1/plans/2026-12', (_) => (200, planJson()));

    await pumpSummary(tester);

    expect(find.text('Informar o saldo da conta'), findsOneWidget);
    expect(find.text('Saldo do mês'), findsNothing);
  });

  testWidgets('sem receitas convida a ver o planejamento', (tester) async {
    api.on(summary, (_) => (200, summaryJson()));

    await pumpSummary(tester);

    expect(find.text('Ver planejamento'), findsWidgets);
    expect(find.text('RECEITAS'), findsOneWidget);
    expect(find.text('Controle de receitas desligado'), findsOneWidget);
  });

  testWidgets('teto de gastos estourado mostra o quanto passou', (
    tester,
  ) async {
    api.on(
      summary,
      (_) => (
        200,
        summaryJson(
          budget: budgetStatusJson(
            amountCents: 100000,
            balanceCents: -50000,
            usedBasisPoints: 15000,
          ),
        ),
      ),
    );

    await pumpSummary(tester);

    expect(find.text('Acima do teto'), findsOneWidget);
    expect(find.text('Passou R\$ 500,00 do teto'), findsOneWidget);
    expect(find.text('150% do teto'), findsOneWidget);
  });

  testWidgets('saldo do mês negativo mostra o que faltou para fechar', (
    tester,
  ) async {
    api.on(
      summary,
      (_) => (
        200,
        summaryJson(
          incomeCents: 847257,
          availableBalanceCents: -29500,
          budget: budgetStatusJson(
            amountCents: 677806,
            balanceCents: -198951,
            usedBasisPoints: 12935,
          ),
        ),
      ),
    );

    await pumpSummary(tester);

    expect(find.text('−R\$ 295,00'), findsOneWidget);
    expect(find.text('Faltaram R\$ 295,00 para fechar o mês'), findsOneWidget);
    expect(find.text('Passou R\$ 1.989,51 do teto'), findsOneWidget);
  });

  testWidgets('sem saldo do mês o card não mostra o rodapé', (tester) async {
    api.on(summary, (_) => (200, summaryJson(budget: budgetStatusJson())));

    await pumpSummary(tester);

    expect(find.text('TETO DE GASTOS'), findsOneWidget);
    expect(find.text('Saldo do mês'), findsNothing);
  });
}
