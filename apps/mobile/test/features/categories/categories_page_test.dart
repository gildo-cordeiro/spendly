import 'dart:ui' show Tristate;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/date/reference_month.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/categories/categories_page.dart';

import '../../support/fake_api.dart';

const list = 'GET /v1/categories';
const spending = 'GET /v1/categories/spending';
const foodId = 'c0000000-0000-4000-8000-000000000001';
const leisureId = 'c0000000-0000-4000-8000-000000000002';

Finder semanticsLabel(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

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
            categoryJson(),
            categoryJson(
              id: leisureId,
              name: 'Lazer',
              icon: 'sports_esports',
              budgetGroup: 'WANTS',
            ),
            categoryJson(
              id: 'c0000000-0000-4000-8000-000000000003',
              name: 'Viagens',
              icon: 'flight',
              budgetGroup: 'WANTS',
              archived: true,
            ),
          ],
        ),
      )
      ..on(spending, (_) => (200, [categorySpendingJson(totalCents: 30000)]));
    repository = ExpenseRepository(await signedInRepository(api));
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          home: const CategoriesPage(month: ReferenceMonth(2026, 12)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('agrupa por 50/30/20 com o gasto do mês vindo da API', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('NECESSIDADES'), findsOneWidget);
    expect(find.text('DESEJOS'), findsOneWidget);
    expect(semanticsLabel('Alimentação, R\$ 300,00'), findsOneWidget);
    expect(semanticsLabel('Lazer, Sem gastos'), findsOneWidget);
    expect(find.text('Arquivadas (1)'), findsOneWidget);
    expect(find.text('Viagens'), findsNothing);

    await tester.tap(find.text('Arquivadas (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Viagens'), findsOneWidget);
  });

  testWidgets('cria uma categoria e recarrega a lista', (tester) async {
    api.on('POST /v1/categories', (_) => (201, categoryJson(name: 'Pets')));
    await pumpPage(tester);

    await tester.tap(find.text('Nova categoria'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Pets');
    await tester.tap(semanticsLabel('Desejos'));
    await tester.pump();
    await tester.tap(semanticsLabel('Rosa'));
    await tester.pump();
    await tester.ensureVisible(semanticsLabel('Pets'));
    await tester.tap(semanticsLabel('Pets'));
    await tester.pump();
    await tester.ensureVisible(find.text('Salvar categoria'));
    await tester.tap(find.text('Salvar categoria'));
    await tester.pumpAndSettle();

    expect(api.requestsTo('POST /v1/categories').single.data, {
      'budgetGroup': 'WANTS',
      'color': '#D46BA3',
      'icon': 'pets',
      'name': 'Pets',
    });
    expect(find.text('Categoria salva.'), findsOneWidget);
    expect(api.requestsTo(list), hasLength(2));
  });

  testWidgets('pede o grupo antes de salvar', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Nova categoria'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Pets');
    await tester.ensureVisible(find.text('Salvar categoria'));
    await tester.tap(find.text('Salvar categoria'));
    await tester.pumpAndSettle();

    expect(find.text('Escolha o grupo.'), findsOneWidget);
    expect(api.requestsTo('POST /v1/categories'), isEmpty);
  });

  testWidgets('com despesas, oferece mover antes de excluir', (tester) async {
    const delete = 'DELETE /v1/categories/$foodId';
    api.on(
      delete,
      (request) => request.queryParameters['moveExpensesTo'] == null
          ? (409, problem(409, 'CATEGORY_IN_USE'))
          : (204, null),
    );
    await pumpPage(tester);

    await tester.tap(semanticsLabel('Alimentação, R\$ 300,00'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Excluir categoria'));
    await tester.tap(find.text('Excluir categoria'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
    await tester.pumpAndSettle();

    expect(find.text('"Alimentação" tem despesas'), findsOneWidget);
    await tester.tap(find.text('Mover despesas e excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Mover despesas para'), findsOneWidget);
    await tester.tap(semanticsLabel('Lazer'));
    await tester.pumpAndSettle();

    expect(
      api.requestsTo(delete).last.queryParameters['moveExpensesTo'],
      leisureId,
    );
    expect(find.text('Despesas movidas e categoria excluída.'), findsOneWidget);
  });

  testWidgets('com despesas, pode arquivar em vez de excluir', (tester) async {
    const delete = 'DELETE /v1/categories/$foodId';
    const archive = 'POST /v1/categories/$foodId/archive';
    api
      ..on(delete, (_) => (409, problem(409, 'CATEGORY_IN_USE')))
      ..on(archive, (_) => (200, categoryJson(archived: true)));
    await pumpPage(tester);

    await tester.tap(semanticsLabel('Alimentação, R\$ 300,00'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Excluir categoria'));
    await tester.tap(find.text('Excluir categoria'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Arquivar categoria'),
      ),
    );
    await tester.pumpAndSettle();

    expect(api.requestsTo(archive), hasLength(1));
    expect(find.text('Categoria arquivada.'), findsOneWidget);
  });

  testWidgets('sem o gasto do mês, não mostra "Sem gastos"', (tester) async {
    await pumpPage(tester);
    api.offline(spending);

    await tester.tap(find.byTooltip('Próximo mês'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Sem conexão'), findsOneWidget);
    expect(find.text('Sem gastos'), findsNothing);
    expect(semanticsLabel('Alimentação, Gasto indisponível'), findsOneWidget);
  });

  testWidgets('edita mantendo cor e ícone fora da lista e reativa', (
    tester,
  ) async {
    const archivedId = 'c0000000-0000-4000-8000-000000000003';
    api
      ..on(
        list,
        (_) => (
          200,
          [
            {
              ...categoryJson(
                id: archivedId,
                name: 'Antiga',
                icon: 'rocket_launch',
                archived: true,
              ),
              'color': '#123456',
            },
          ],
        ),
      )
      ..on(
        'POST /v1/categories/$archivedId/unarchive',
        (_) => (200, categoryJson(id: archivedId, name: 'Antiga')),
      );
    await pumpPage(tester);

    await tester.tap(find.text('Arquivadas (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Antiga'));
    await tester.pumpAndSettle();

    expect(find.text('Editar categoria'), findsOneWidget);
    expect(
      tester
          .getSemantics(semanticsLabel('Cor atual'))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(semanticsLabel('rocket_launch'), findsOneWidget);
    expect(
      tester
          .getSemantics(semanticsLabel('Necessidades'))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );

    await tester.ensureVisible(find.text('Reativar categoria'));
    await tester.tap(find.text('Reativar categoria'));
    await tester.pumpAndSettle();

    expect(
      api.requestsTo('POST /v1/categories/$archivedId/unarchive'),
      hasLength(1),
    );
    expect(find.text('Categoria reativada.'), findsOneWidget);
  });
}
