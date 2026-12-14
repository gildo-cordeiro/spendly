import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/api/api_failure.dart';
import 'package:spendly/core/date/reference_month.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/tasks/tasks_cubit.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../support/fake_api.dart';

const list = 'GET /v1/expenses';
const expenseId = 'e0000000-0000-4000-8000-000000000001';
const remove = 'DELETE /v1/expenses/$expenseId';
const december = ReferenceMonth(2026, 12);

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
  });

  blocTest<TasksCubit, TasksState>(
    'carrega as despesas do mês pedido',
    setUp: () =>
        api.on(list, (_) => (200, [monthlyExpenseJson(expenseJson())])),
    build: () => TasksCubit(repository, december),
    act: (cubit) => cubit.load(),
    expect: () => [
      const TasksState(month: december),
      isA<TasksState>()
          .having((s) => s.status, 'status', TasksStatus.loaded)
          .having(
            (s) => s.expenses.single.expense.description,
            'item',
            'Mercado',
          ),
    ],
    verify: (_) =>
        expect(api.requestsTo(list).single.queryParameters['month'], '2026-12'),
  );

  blocTest<TasksCubit, TasksState>(
    'sem rede mostra o erro',
    setUp: () => api.offline(list),
    build: () => TasksCubit(repository, december),
    act: (cubit) => cubit.load(),
    expect: () => [
      const TasksState(month: december),
      TasksState(
        month: december,
        status: TasksStatus.failed,
        message: const NetworkFailure().message,
      ),
    ],
  );

  blocTest<TasksCubit, TasksState>(
    'ao trocar de mês busca o novo mês sem mostrar a lista anterior',
    setUp: () => api.on(list, (_) => (200, <Object>[])),
    build: () => TasksCubit(repository, december),
    seed: () => TasksState(
      month: december,
      status: TasksStatus.loaded,
      expenses: [
        standardSerializers.deserializeWith(
          MonthlyExpense.serializer,
          monthlyExpenseJson(expenseJson()),
        )!,
      ],
    ),
    act: (cubit) => cubit.load(december.next),
    expect: () => [
      TasksState(month: december.next),
      TasksState(month: december.next, status: TasksStatus.loaded),
    ],
  );

  blocTest<TasksCubit, TasksState>(
    'recarrega quando uma despesa é excluída',
    setUp: () {
      api.on(remove, (_) => (204, null));
      api.on(list, (_) => (200, <Object>[]));
    },
    build: () => TasksCubit(repository, december),
    act: (_) => repository.delete(expenseId),
    wait: const Duration(milliseconds: 50),
    expect: () => [
      const TasksState(month: december),
      const TasksState(month: december, status: TasksStatus.loaded),
    ],
  );
}
