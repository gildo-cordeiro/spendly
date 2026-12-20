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
    final context = tester.element(find.text('Total gasto no mês'));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(context.palette, SpendlyPalette.dark);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(
      scaffold.backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      SpendlyDarkColors.background,
    );
  });

  testWidgets('mostra totais, categorias e próximas parcelas da API', (
    tester,
  ) async {
    api.on(
      summary,
      (_) => (
        200,
        summaryJson(
          byCategory: [
            categoryShareJson(totalCents: 30000, shareBasisPoints: 6978),
            categoryShareJson(
              category: categoryJson(
                id: 'c0000000-0000-4000-8000-000000000002',
                name: 'Lazer',
                icon: 'sports_esports',
              ),
              shareBasisPoints: 3022,
            ),
          ],
          upcomingInstallments: [upcomingInstallmentJson()],
        ),
      ),
    );

    await pumpSummary(tester);

    expect(find.text('R\$ 429,90'), findsOneWidget);
    expect(find.text('R\$ 300,00'), findsNWidgets(2));
    expect(find.text('R\$ 129,90'), findsNWidgets(2));
    expect(find.text('69,78%'), findsOneWidget);
    expect(
      semanticsLabel('Lazer: R\$ 129,90, 30,22% do total'),
      findsOneWidget,
    );
    expect(
      semanticsLabel(
        'Geladeira, Parcela 3 de 3, Alimentação, vence 10/01/2027, '
        'R\$ 1.000,00',
      ),
      findsOneWidget,
    );
    expect(find.text('Geladeira'), findsOneWidget);
    expect(
      find.text('Parcela 3 de 3 · Alimentação · vence 10/01/2027'),
      findsOneWidget,
    );
    expect(find.text('R\$ 1.000,00'), findsOneWidget);
  });

  testWidgets('mês sem despesas mostra zero e os vazios', (tester) async {
    api.on(
      summary,
      (_) => (200, summaryJson(totalCents: 0, paidCents: 0, pendingCents: 0)),
    );

    await pumpSummary(tester);

    expect(find.text('R\$ 0,00'), findsNWidgets(3));
    expect(find.text('Nenhuma despesa em Dezembro de 2026.'), findsOneWidget);
    expect(
      find.text('Nenhuma parcela pendente nos próximos meses.'),
      findsOneWidget,
    );
  });

  testWidgets('filtra por compartilhadas na API', (tester) async {
    api.on(summary, (_) => (200, summaryJson()));

    await pumpSummary(tester);
    await tester.tap(find.text('Compartilhada'));
    await tester.pumpAndSettle();

    expect(api.requestsTo(summary).last.queryParameters['scope'], 'SHARED');
    expect(
      find.text('Nenhuma despesa compartilhada em Dezembro de 2026.'),
      findsOneWidget,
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
    expect(find.text('Total gasto no mês'), findsNothing);

    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    expect(find.text('Total gasto no mês'), findsOneWidget);
  });

  testWidgets('sem rede mostra o erro e tenta de novo', (tester) async {
    api.offline(summary);

    await pumpSummary(tester);
    expect(find.text('Tentar de novo'), findsOneWidget);

    api.on(summary, (_) => (200, summaryJson()));
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();

    expect(find.text('Tentar de novo'), findsNothing);
    expect(find.text('R\$ 429,90'), findsOneWidget);
  });
}
