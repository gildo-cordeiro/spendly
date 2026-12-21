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

  testWidgets('mostra quem registrou só no perfil Casal', (tester) async {
    api.on(
      summary,
      (_) => (
        200,
        summaryJson(
          byRegistrant: [
            {
              'userId': 'u0000000-0000-4000-8000-000000000001',
              'name': 'Gildo',
              'totalCents': 24934,
              'shareBasisPoints': 5800,
            },
            {
              'userId': 'u0000000-0000-4000-8000-000000000002',
              'name': 'Alex',
              'totalCents': 18056,
              'shareBasisPoints': 4200,
            },
          ],
        ),
      ),
    );

    await pumpSummary(tester);
    expect(find.text('Quem registrou'), findsNothing);

    repository.useProfile('COUPLE');
    await pumpSummary(tester);
    expect(find.text('Quem registrou'), findsOneWidget);
    expect(semanticsLabel('Gildo: R\$ 249,34, 58% do total'), findsOneWidget);
    expect(semanticsLabel('Alex: R\$ 180,56, 42% do total'), findsOneWidget);
  });

  testWidgets('avisa quando o casal não registrou despesas no mês', (
    tester,
  ) async {
    api.on(summary, (_) => (200, summaryJson()));
    repository.useProfile('COUPLE');

    await pumpSummary(tester);

    expect(find.text('Quem registrou'), findsOneWidget);
    expect(find.text('Nenhuma despesa do casal neste mês.'), findsOneWidget);
  });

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

    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpSummary(tester);

    expect(find.text('R\$ 429,90'), findsNWidgets(2));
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

    expect(find.text('R\$ 0,00'), findsWidgets);
    expect(find.text('Nenhuma despesa em Dezembro de 2026.'), findsOneWidget);
    expect(
      find.text('Nenhuma parcela pendente nos próximos meses.'),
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
    expect(find.text('R\$ 429,90'), findsNWidgets(2));
  });

  testWidgets(
    'mostra o teto de gastos, receitas e os indicadores 50/30/20 da API',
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
            ),
          ),
        )
        ..on('GET /v1/plans/2026-12', (_) => (200, planJson()));

      await pumpSummary(tester);

      expect(find.text('TETO DE GASTOS'), findsOneWidget);
      expect(find.text('Controlado'), findsOneWidget);
      expect(find.text('R\$ 2.350,00 restantes'), findsOneWidget);
      expect(find.text('Saldo disponível'), findsOneWidget);
      expect(find.text('R\$ 4.570,10'), findsOneWidget);
      expect(find.text('41,25% utilizado'), findsOneWidget);
      expect(find.text('RECEITAS'), findsOneWidget);
      expect(find.text('R\$ 5.000,00'), findsOneWidget);
      expect(find.text('Método 50/30/20'), findsOneWidget);
      expect(find.text('Necessidades · 50%'), findsOneWidget);
      expect(find.text('Desejos · 30%'), findsOneWidget);
      expect(find.text('R\$ 1.650,00 de R\$ 1.500,00'), findsOneWidget);
      expect(
        semanticsLabel(
          'Desejos, 30% da renda: R\$ 1.650,00 de R\$ 1.500,00, acima do planejado',
        ),
        findsOneWidget,
      );
      expect(find.text('Editar planejamento'), findsOneWidget);
    },
  );

  testWidgets('sem receitas convida a ver o planejamento', (tester) async {
    api.on(summary, (_) => (200, summaryJson()));

    await pumpSummary(tester);

    expect(find.text('Ver planejamento'), findsNWidgets(3));
    expect(find.text('RECEITAS'), findsOneWidget);
    expect(find.text('Controle de receitas desligado'), findsOneWidget);
    expect(find.text('Saldo disponível'), findsNothing);
    expect(
      find.textContaining('Cadastre as receitas de Dezembro de 2026'),
      findsOneWidget,
    );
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
    expect(find.text('Acima em R\$ 500,00'), findsOneWidget);
    expect(find.text('150% utilizado'), findsOneWidget);
  });
}
