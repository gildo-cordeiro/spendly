import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/api/api_failure.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/tasks/tasks_cubit.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../support/fake_api.dart';

const list = 'GET /v1/expenses/daily';
const expenseId = 'e0000000-0000-4000-8000-000000000001';
const remove = 'DELETE /v1/expenses/$expenseId';
final today = Date(2026, 12, 10);

Map<String, Object?> incomeJson(String id, String date) => {
  'id': '10000000-0000-4000-8000-00000000000${id.substring(1)}',
  'description': 'Pix de Maria Exemplo $id',
  'amountCents': 15500,
  'date': date,
  'referenceMonth': date.substring(0, 7),
  'recurring': false,
  'createdAt': '2026-12-10T09:00:00Z',
};

DateTime morning() => DateTime(2026, 12, 10, 9);

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
  });

  blocTest<TasksCubit, TasksState>(
    'pede à API as tarefas de hoje',
    setUp: () =>
        api.on(list, (_) => (200, [monthlyExpenseJson(expenseJson())])),
    build: () => TasksCubit(repository, morning),
    act: (cubit) => cubit.load(),
    expect: () => [
      TasksState(day: today),
      isA<TasksState>()
          .having((s) => s.status, 'status', TasksStatus.loaded)
          .having(
            (s) => s.expenses.single.expense.description,
            'item',
            'Mercado',
          ),
    ],
    verify: (_) => expect(
      api.requestsTo(list).single.queryParameters['date'],
      '2026-12-10',
    ),
  );

  blocTest<TasksCubit, TasksState>(
    'traz as receitas da data do dia e ignora as de outros dias',
    setUp: () {
      api.on(list, (_) => (200, <Object>[]));
      api.on(
        'GET /v1/incomes',
        (_) => (
          200,
          [incomeJson('i1', '2026-12-10'), incomeJson('i2', '2026-12-09')],
        ),
      );
    },
    build: () => TasksCubit(repository, morning),
    act: (cubit) => cubit.load(),
    verify: (cubit) => expect(
      cubit.state.incomes.map((income) => income.description),
      ['Pix de Maria Exemplo i1'],
    ),
  );

  blocTest<TasksCubit, TasksState>(
    'receita fixa de um mês futuro aparece no dia dela',
    setUp: () {
      api.on(list, (_) => (200, <Object>[]));
      api.on(
        'GET /v1/incomes',
        (request) => (
          200,
          request.queryParameters['month'] == '2027-01'
              ? [
                  {...incomeJson('i3', '2027-01-05'), 'recurring': true},
                  incomeJson('i4', '2027-01-20'),
                ]
              : <Object>[],
        ),
      );
    },
    build: () => TasksCubit(repository, () => DateTime(2027, 1, 5, 9)),
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      expect(cubit.state.incomes, hasLength(1));
      expect(cubit.state.incomes.single.recurring, isTrue);
    },
  );

  blocTest<TasksCubit, TasksState>(
    'sem rede mostra o erro',
    setUp: () => api.offline(list),
    build: () => TasksCubit(repository, morning),
    act: (cubit) => cubit.load(),
    expect: () => [
      TasksState(day: today),
      TasksState(
        day: today,
        status: TasksStatus.failed,
        message: const NetworkFailure().message,
      ),
    ],
  );

  group('navegando pelos dias', () {
    setUp(() => api.on(list, (_) => (200, <Object>[])));

    blocTest<TasksCubit, TasksState>(
      'volta um dia e pede a data anterior',
      build: () => TasksCubit(repository, morning),
      act: (cubit) => cubit.previousDay(),
      expect: () => [
        TasksState(day: Date(2026, 12, 9), today: today),
        TasksState(
          day: Date(2026, 12, 9),
          today: today,
          status: TasksStatus.loaded,
        ),
      ],
      verify: (_) => expect(
        api.requestsTo(list).single.queryParameters['date'],
        '2026-12-09',
      ),
    );

    blocTest<TasksCubit, TasksState>(
      'avança um dia atravessando a virada do ano',
      build: () => TasksCubit(repository, () => DateTime(2026, 12, 31, 9)),
      act: (cubit) => cubit.nextDay(),
      verify: (_) => expect(
        api.requestsTo(list).single.queryParameters['date'],
        '2027-01-01',
      ),
    );

    blocTest<TasksCubit, TasksState>(
      'volta para hoje',
      build: () => TasksCubit(repository, morning),
      act: (cubit) async {
        await cubit.nextDay();
        await cubit.goToToday();
      },
      verify: (cubit) {
        expect(cubit.state.day, today);
        expect(cubit.state.isToday, isTrue);
      },
    );

    blocTest<TasksCubit, TasksState>(
      'na virada, quem olha outro dia continua nele',
      build: () => TasksCubit(repository, () => DateTime(2026, 12, 11, 0, 5)),
      seed: () => TasksState(
        day: Date(2026, 12, 8),
        today: today,
        status: TasksStatus.loaded,
      ),
      act: (cubit) => cubit.refreshIfDayChanged(),
      verify: (cubit) {
        expect(cubit.state.day, Date(2026, 12, 8));
        expect(cubit.state.today, Date(2026, 12, 11));
      },
    );
  });

  group('na virada do dia', () {
    var now = morning();

    blocTest<TasksCubit, TasksState>(
      'busca o novo dia sem mostrar a lista anterior',
      setUp: () {
        now = morning();
        api.on(list, (_) => (200, <Object>[]));
      },
      build: () => TasksCubit(repository, () => now),
      seed: () => TasksState(
        day: today,
        status: TasksStatus.loaded,
        expenses: [
          standardSerializers.deserializeWith(
            MonthlyExpense.serializer,
            monthlyExpenseJson(expenseJson()),
          )!,
        ],
      ),
      act: (cubit) {
        now = DateTime(2026, 12, 11, 0, 5);
        return cubit.refreshIfDayChanged();
      },
      expect: () => [
        TasksState(day: Date(2026, 12, 11)),
        TasksState(day: Date(2026, 12, 11), status: TasksStatus.loaded),
      ],
    );

    blocTest<TasksCubit, TasksState>(
      'no mesmo dia não busca de novo',
      build: () => TasksCubit(repository, morning),
      seed: () => TasksState(day: today, status: TasksStatus.loaded),
      act: (cubit) => cubit.refreshIfDayChanged(),
      expect: () => <TasksState>[],
      verify: (_) => expect(api.requestsTo(list), isEmpty),
    );
  });

  blocTest<TasksCubit, TasksState>(
    'recarrega quando uma despesa é excluída',
    setUp: () {
      api.on(remove, (_) => (204, null));
      api.on(list, (_) => (200, <Object>[]));
    },
    build: () => TasksCubit(repository, morning),
    act: (_) => repository.delete(expenseId),
    wait: const Duration(milliseconds: 50),
    expect: () => [
      TasksState(day: today),
      TasksState(day: today, status: TasksStatus.loaded),
    ],
  );
}
