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
const comparison = 'GET /v1/categories/comparison';
const foodId = 'c0000000-0000-4000-8000-000000000001';
const leisureId = 'c0000000-0000-4000-8000-000000000002';
const salaryId = 'c0000000-0000-4000-8000-000000000009';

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
        (request) => (
          200,
          request.queryParameters['kind'] == 'INCOME'
              ? [
                  categoryJson(
                    id: salaryId,
                    name: 'Salário',
                    icon: 'payments',
                    budgetGroup: 'UNCLASSIFIED',
                    kind: 'INCOME',
                  ),
                ]
              : [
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
    expect(find.text('RECEITAS'), findsOneWidget);
    expect(semanticsLabel('Salário, Receita'), findsOneWidget);
    expect(find.text('Arquivadas (1)'), findsOneWidget);
    expect(find.text('Viagens'), findsNothing);

    await tester.tap(find.text('Arquivadas (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Viagens'), findsOneWidget);
  });

  testWidgets('mostra o que mudou e o selo de variação por categoria', (
    tester,
  ) async {
    final food = categoryChangeJson();
    api.on(
      comparison,
      (_) => (
        200,
        categoryComparisonJson(
          items: [
            food,
            categoryChangeJson(
              category: categoryJson(
                id: leisureId,
                name: 'Lazer',
                icon: 'sports_esports',
                budgetGroup: 'WANTS',
              ),
              totalCents: 39000,
              previousTotalCents: 60000,
              changeBasisPoints: -3500,
              trend: 'DOWN',
            ),
          ],
          biggestIncrease: food,
        ),
      ),
    );
    await pumpPage(tester);

    expect(find.text('O que mudou no mês'), findsOneWidget);
    expect(find.text('▲ 20%'), findsOneWidget);
    expect(find.text('▼ 35%'), findsOneWidget);
    expect(
      semanticsLabel('Alimentação, R\$ 300,00, variação ▲ 20%'),
      findsOneWidget,
    );
  });

  testWidgets('sem a comparação a lista continua igual', (tester) async {
    await pumpPage(tester);

    expect(find.text('O que mudou no mês'), findsNothing);
    expect(semanticsLabel('Alimentação, R\$ 300,00'), findsOneWidget);
  });

  testWidgets('mostra o uso do limite da categoria', (tester) async {
    api.on(
      spending,
      (_) => (
        200,
        [
          categorySpendingJson(
            totalCents: 82000,
            category: categoryJson(monthlyLimitCents: 100000),
            limit: {
              'limitCents': 100000,
              'usedBasisPoints': 8200,
              'remainingCents': 18000,
              'status': 'NEAR_LIMIT',
            },
          ),
          categorySpendingJson(
            totalCents: 34000,
            category: categoryJson(
              id: leisureId,
              name: 'Lazer',
              budgetGroup: 'WANTS',
              monthlyLimitCents: 30000,
            ),
            limit: {
              'limitCents': 30000,
              'usedBasisPoints': 11333,
              'remainingCents': -4000,
              'status': 'EXCEEDED',
            },
          ),
        ],
      ),
    );
    await pumpPage(tester);

    expect(find.text('82% de R\$ 1.000,00'), findsOneWidget);
    expect(find.text('Estourou o limite de R\$ 300,00'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNWidgets(2));
  });

  testWidgets('salva o limite mensal digitado', (tester) async {
    api.on('POST /v1/categories', (_) => (201, categoryJson(name: 'Pets')));
    await pumpPage(tester);

    await tester.tap(find.text('Nova categoria'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Pets');
    await tester.tap(semanticsLabel('Desejos'));
    await tester.pump();
    await tester.ensureVisible(find.text('Limite mensal (opcional)'));
    await tester.enterText(find.byType(TextFormField).at(1), '50000');
    await tester.ensureVisible(find.text('Salvar categoria'));
    await tester.tap(find.text('Salvar categoria'));
    await tester.pumpAndSettle();

    expect(
      api.requestsTo('POST /v1/categories').single.data,
      containsPair('monthlyLimitCents', 50000),
    );
  });

  testWidgets('cria uma categoria e recarrega a lista', (tester) async {
    api.on('POST /v1/categories', (_) => (201, categoryJson(name: 'Pets')));
    await pumpPage(tester);

    await tester.tap(find.text('Nova categoria'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Pets');
    await tester.tap(semanticsLabel('Desejos'));
    await tester.pump();
    await tester.ensureVisible(semanticsLabel('Rosa'));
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
      'kind': 'EXPENSE',
      'name': 'Pets',
    });
    expect(find.text('Categoria salva.'), findsOneWidget);
    expect(api.requestsTo(list), hasLength(4));
  });

  testWidgets('cria uma categoria de receita sem grupo 50/30/20', (
    tester,
  ) async {
    api.on(
      'POST /v1/categories',
      (_) => (
        201,
        categoryJson(
          name: 'Freela',
          kind: 'INCOME',
          budgetGroup: 'UNCLASSIFIED',
        ),
      ),
    );
    await pumpPage(tester);

    await tester.tap(find.text('Nova categoria'));
    await tester.pumpAndSettle();
    await tester.tap(semanticsLabel('Receita'));
    await tester.pump();
    expect(find.text('Grupo 50/30/20'), findsNothing);
    await tester.enterText(find.byType(TextFormField), 'Freela');
    await tester.ensureVisible(find.text('Salvar categoria'));
    await tester.tap(find.text('Salvar categoria'));
    await tester.pumpAndSettle();

    final body =
        api.requestsTo('POST /v1/categories').single.data
            as Map<String, Object?>;
    expect(body['kind'], 'INCOME');
    expect(body.containsKey('budgetGroup'), isFalse);
    expect(find.text('Categoria salva.'), findsOneWidget);
  });

  testWidgets('receita em uso só oferece arquivar', (tester) async {
    api.on(
      'DELETE /v1/categories/$salaryId',
      (_) => (409, problem(409, 'CATEGORY_IN_USE')),
    );
    await pumpPage(tester);

    await tester.tap(semanticsLabel('Salário, Receita'));
    await tester.pumpAndSettle();
    expect(find.text('Tipo'), findsNothing);
    expect(find.text('Grupo 50/30/20'), findsNothing);
    await tester.ensureVisible(find.text('Excluir categoria'));
    await tester.tap(find.text('Excluir categoria'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();

    expect(find.text('"Salário" tem receitas'), findsOneWidget);
    expect(find.text('Mover despesas e excluir'), findsNothing);
  });

  testWidgets('pede o grupo antes de salvar', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Nova categoria'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Pets');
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

  testWidgets('apagar o limite ao editar envia 0 para removê-lo', (
    tester,
  ) async {
    api
      ..on(
        spending,
        (_) => (
          200,
          [
            categorySpendingJson(
              totalCents: 1000,
              category: categoryJson(monthlyLimitCents: 100000),
              limit: {
                'limitCents': 100000,
                'usedBasisPoints': 100,
                'remainingCents': 99000,
                'status': 'ON_TRACK',
              },
            ),
          ],
        ),
      )
      ..on(
        list,
        (request) => (
          200,
          request.queryParameters['kind'] == 'INCOME'
              ? <Object>[]
              : [categoryJson(monthlyLimitCents: 100000)],
        ),
      )
      ..on(
        'PUT /v1/categories/$foodId',
        (_) => (200, categoryJson(name: 'Alimentação')),
      );
    await pumpPage(tester);

    await tester.tap(find.text('Alimentação'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Limite mensal (opcional)'));
    await tester.enterText(find.byType(TextFormField).at(1), '');
    await tester.ensureVisible(find.text('Salvar categoria'));
    await tester.tap(find.text('Salvar categoria'));
    await tester.pumpAndSettle();

    expect(
      api.requestsTo('PUT /v1/categories/$foodId').single.data,
      containsPair('monthlyLimitCents', 0),
    );
  });

  testWidgets('edita mantendo cor e ícone fora da lista e reativa', (
    tester,
  ) async {
    const archivedId = 'c0000000-0000-4000-8000-000000000003';
    api
      ..on(
        list,
        (request) => (
          200,
          request.queryParameters['kind'] == 'INCOME'
              ? <Object>[]
              : [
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
