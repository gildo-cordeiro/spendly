import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/date/reference_month.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/monthly_sheet/monthly_sheet_cubit.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../support/fake_api.dart';

const list = 'GET /v1/expenses';
const summary = 'GET /v1/summaries/2026-12';
const categories = 'GET /v1/categories';
const expenseId = 'e0000000-0000-4000-8000-000000000001';
const pay = 'POST /v1/expenses/$expenseId/installments/1/pay';
const december = ReferenceMonth(2026, 12);

MonthlyExpense monthly(Map<String, Object?> expense) => standardSerializers
    .deserializeWith(MonthlyExpense.serializer, monthlyExpenseJson(expense))!;

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
    api
      ..on(summary, (_) => (200, summaryJson()))
      ..on(categories, (_) => (200, [categoryJson()]));
  });

  blocTest<MonthlySheetCubit, MonthlySheetState>(
    'carrega despesas, resumo e categorias do mês',
    setUp: () =>
        api.on(list, (_) => (200, [monthlyExpenseJson(expenseJson())])),
    build: () => MonthlySheetCubit(repository, december),
    act: (cubit) => cubit.load(),
    skip: 1,
    expect: () => [
      isA<MonthlySheetState>()
          .having((s) => s.status, 'status', SheetStatus.loaded)
          .having((s) => s.expenses, 'despesas', hasLength(1))
          .having((s) => s.summary?.totalCents, 'total', 42990)
          .having((s) => s.categories, 'categorias', hasLength(1)),
    ],
  );

  blocTest<MonthlySheetCubit, MonthlySheetState>(
    'filtros de categoria e pagamento vão para a API',
    setUp: () => api.on(list, (_) => (200, <Object>[])),
    build: () => MonthlySheetCubit(repository, december),
    act: (cubit) => cubit.applyFilters(
      const SheetFilters(
        categoryId: 'c0000000-0000-4000-8000-000000000001',
        paymentMethod: 'CREDIT',
      ),
    ),
    verify: (_) {
      expect(api.requestsTo(list).single.queryParameters, {
        'month': '2026-12',
        'categoryId': 'c0000000-0000-4000-8000-000000000001',
        'paymentMethod': 'CREDIT',
        'profile': 'PERSONAL',
      });
    },
  );

  blocTest<MonthlySheetCubit, MonthlySheetState>(
    'filtros de cartão e sem cartão vão para a API',
    setUp: () => api.on(list, (_) => (200, <Object>[])),
    build: () => MonthlySheetCubit(repository, december),
    act: (cubit) async {
      await cubit.applyFilters(
        const SheetFilters(cardId: 'd0000000-0000-4000-8000-000000000001'),
      );
      await cubit.applyFilters(const SheetFilters(withoutCard: true));
    },
    verify: (_) {
      final requests = api.requestsTo(list);
      expect(requests.first.queryParameters['cardId'], isNotNull);
      expect(requests.last.queryParameters['withoutCard'], 'true');
      expect(requests.last.queryParameters.containsKey('cardId'), isFalse);
    },
  );

  blocTest<MonthlySheetCubit, MonthlySheetState>(
    'status filtra a lista já carregada sem nova chamada',
    build: () => MonthlySheetCubit(repository, december),
    seed: () => MonthlySheetState(
      month: december,
      status: SheetStatus.loaded,
      expenses: [
        monthly(expenseJson()),
        monthly(
          expenseJson(
            id: 'e0000000-0000-4000-8000-000000000002',
            description: 'Luz',
            installments: [installmentJson(paid: true)],
          ),
        ),
      ],
    ),
    act: (cubit) => cubit.applyFilters(
      const SheetFilters(paymentStatus: PaymentStatusFilter.paid),
    ),
    verify: (cubit) {
      expect(cubit.state.visibleExpenses.single.expense.description, 'Luz');
      expect(api.requestsTo(list), isEmpty);
    },
  );

  blocTest<MonthlySheetCubit, MonthlySheetState>(
    'marca a parcela como paga e recarrega',
    setUp: () {
      api.on(pay, (_) => (200, expenseJson()));
      api.on(list, (_) => (200, <Object>[]));
    },
    build: () => MonthlySheetCubit(repository, december),
    act: (cubit) async {
      final failure = await cubit.togglePaid(monthly(expenseJson()));
      expect(failure, isNull);
    },
    wait: const Duration(milliseconds: 50),
    verify: (cubit) {
      expect(api.requestsTo(pay), hasLength(1));
      expect(api.requestsTo(list), hasLength(1));
      expect(cubit.state.updating, isEmpty);
    },
  );

  blocTest<MonthlySheetCubit, MonthlySheetState>(
    'resumo fora do ar não esconde a lista',
    setUp: () {
      api.offline(summary);
      api.on(list, (_) => (200, [monthlyExpenseJson(expenseJson())]));
    },
    build: () => MonthlySheetCubit(repository, december),
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      expect(cubit.state.status, SheetStatus.loaded);
      expect(cubit.state.expenses, hasLength(1));
      expect(cubit.state.summaryError, isNotNull);
    },
  );
}
