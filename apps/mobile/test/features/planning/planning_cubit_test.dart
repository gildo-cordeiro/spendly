import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/date/reference_month.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/planning/planning_cubit.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../support/fake_api.dart';

const month = ReferenceMonth(2026, 12);

void main() {
  late FakeApi api;
  late PlanningCubit cubit;

  setUp(() async {
    api = FakeApi();
    cubit = PlanningCubit(
      ExpenseRepository(await signedInRepository(api)),
      month,
    );
    api
      ..on('GET /v1/incomes', (_) => (200, <Object?>[]))
      ..on('GET /v1/plans/2026-12', (_) => (200, planWithoutIncomeJson()));
  });

  tearDown(() => cubit.close());

  test('carrega planejamento e receitas do mês', () async {
    api
      ..on('GET /v1/plans/2026-12', (_) => (200, planJson()))
      ..on('GET /v1/incomes', (_) => (200, [incomeJson()]));

    await cubit.load();

    expect(cubit.state.status, PlanningStatus.loaded);
    expect(cubit.state.plan?.incomeCents, 500000);
    expect(cubit.state.incomes.single.description, 'Salário');
    expect(api.requestsTo('GET /v1/incomes').single.queryParameters, {
      'month': '2026-12',
      'profile': 'PERSONAL',
    });
  });

  test('mês sem receitas carrega o plano padrão com renda zero', () async {
    await cubit.load();

    expect(cubit.state.status, PlanningStatus.loaded);
    expect(cubit.state.plan?.incomeCents, 0);
    expect(cubit.state.incomes, isEmpty);
  });

  test(
    'salvar o planejamento envia os percentuais e recarrega com aviso',
    () async {
      api.on('PUT /v1/plans/2026-12', (_) => (200, planJson()));
      await cubit.load();

      await cubit.savePlan(
        PlanRequest(
          (b) => b
            ..needsBasisPoints = 6000
            ..wantsBasisPoints = 2500
            ..savingsBasisPoints = 1500,
        ),
      );

      expect(api.requestsTo('PUT /v1/plans/2026-12').single.data, {
        'needsBasisPoints': 6000,
        'wantsBasisPoints': 2500,
        'savingsBasisPoints': 1500,
      });
      expect(cubit.state.message, 'Planejamento salvo.');
      expect(cubit.state.error, isFalse);
      expect(cubit.state.busy, isFalse);
      expect(api.requestsTo('GET /v1/plans/2026-12'), hasLength(2));
    },
  );

  test('restaurar o padrão envia o plano sem percentuais', () async {
    api.on('PUT /v1/plans/2026-12', (_) => (200, planJson()));
    await cubit.load();

    await cubit.restoreDefaultPlan();

    expect(api.requestsTo('PUT /v1/plans/2026-12').single.data, isEmpty);
    expect(cubit.state.message, 'Percentuais voltaram para 50/30/20.');
  });

  test('mostra o erro da API quando os percentuais não fecham', () async {
    api.on(
      'PUT /v1/plans/2026-12',
      (_) => (
        400,
        problem(
          400,
          'INVALID_PERCENTAGES',
          'Os percentuais precisam somar 100%.',
        ),
      ),
    );
    await cubit.load();

    await cubit.savePlan(PlanRequest((b) => b.needsBasisPoints = 5000));

    expect(cubit.state.error, isTrue);
    expect(cubit.state.message, isNotNull);
    expect(cubit.state.busy, isFalse);
  });

  test('se o recarregamento falha depois da ação, mantém o erro', () async {
    api.on('PUT /v1/plans/2026-12', (_) => (200, planJson()));
    await cubit.load();
    api.offline('GET /v1/incomes');

    await cubit.restoreDefaultPlan();

    expect(cubit.state.status, PlanningStatus.failed);
    expect(cubit.state.error, isTrue);
    expect(cubit.state.message, isNot('Percentuais voltaram para 50/30/20.'));
    expect(cubit.state.busy, isFalse);
  });
}
