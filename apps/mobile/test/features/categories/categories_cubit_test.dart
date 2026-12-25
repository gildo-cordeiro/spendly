import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/date/reference_month.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/categories/categories_cubit.dart';

import '../../support/fake_api.dart';

const list = 'GET /v1/categories';
const spending = 'GET /v1/categories/spending';
const comparison = 'GET /v1/categories/comparison';
const december = ReferenceMonth(2026, 12);

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
  });

  blocTest<CategoriesCubit, CategoriesState>(
    'carrega ativas, arquivadas e o gasto do mês',
    setUp: () {
      api
        ..on(
          list,
          (request) => (
            200,
            request.queryParameters['kind'] == 'INCOME'
                ? [
                    categoryJson(
                      id: 'c0000000-0000-4000-8000-000000000009',
                      name: 'Salário',
                      kind: 'INCOME',
                      budgetGroup: 'UNCLASSIFIED',
                    ),
                  ]
                : [
                    categoryJson(),
                    categoryJson(
                      id: 'c0000000-0000-4000-8000-000000000002',
                      name: 'Viagens',
                      archived: true,
                    ),
                  ],
          ),
        )
        ..on(spending, (_) => (200, [categorySpendingJson(totalCents: 4500)]));
    },
    build: () => CategoriesCubit(repository, december),
    act: (cubit) => cubit.load(),
    skip: 1,
    expect: () => [
      isA<CategoriesState>()
          .having((s) => s.status, 'status', CategoriesStatus.loaded)
          .having((s) => s.active.single.name, 'ativa', 'Alimentação')
          .having((s) => s.activeIncome.single.name, 'receita', 'Salário')
          .having((s) => s.archived.single.name, 'arquivada', 'Viagens')
          .having((s) => s.spentCents, 'gasto', {
            'c0000000-0000-4000-8000-000000000001': 4500,
          }),
    ],
    verify: (_) {
      expect(
        api.requestsTo(list).map((r) => r.queryParameters['kind']),
        unorderedEquals(['EXPENSE', 'INCOME']),
      );
      expect(
        api.requestsTo(list).map((r) => r.queryParameters['includeArchived']),
        everyElement(isTrue),
      );
      expect(
        api.requestsTo(spending).single.queryParameters['month'],
        '2026-12',
      );
    },
  );

  blocTest<CategoriesCubit, CategoriesState>(
    'mostra a falha de rede',
    setUp: () {
      api
        ..offline(list)
        ..on(spending, (_) => (200, <Object>[]));
    },
    build: () => CategoriesCubit(repository, december),
    act: (cubit) => cubit.load(),
    skip: 1,
    expect: () => [
      isA<CategoriesState>()
          .having((s) => s.status, 'status', CategoriesStatus.failed)
          .having((s) => s.message, 'mensagem', contains('Sem conexão')),
    ],
  );

  blocTest<CategoriesCubit, CategoriesState>(
    'carrega a comparação com o mês anterior',
    setUp: () {
      api
        ..on(list, (_) => (200, [categoryJson()]))
        ..on(spending, (_) => (200, <Object>[]))
        ..on(
          comparison,
          (_) => (200, categoryComparisonJson(items: [categoryChangeJson()])),
        );
    },
    build: () => CategoriesCubit(repository, december),
    act: (cubit) => cubit.load(),
    skip: 1,
    expect: () => [
      isA<CategoriesState>()
          .having((s) => s.status, 'status', CategoriesStatus.loaded)
          .having(
            (s) => s.comparison?.items.single.changeBasisPoints,
            'variação',
            2000,
          ),
    ],
    verify: (_) {
      expect(
        api.requestsTo(comparison).single.queryParameters['month'],
        '2026-12',
      );
    },
  );

  blocTest<CategoriesCubit, CategoriesState>(
    'falha na comparação não derruba as categorias',
    setUp: () {
      api
        ..on(list, (_) => (200, [categoryJson()]))
        ..on(spending, (_) => (200, <Object>[]))
        ..offline(comparison);
    },
    build: () => CategoriesCubit(repository, december),
    act: (cubit) => cubit.load(),
    skip: 1,
    expect: () => [
      isA<CategoriesState>()
          .having((s) => s.status, 'status', CategoriesStatus.loaded)
          .having((s) => s.comparison, 'comparação', isNull),
    ],
  );
}
