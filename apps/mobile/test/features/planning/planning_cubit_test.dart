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
    api.on(
      'GET /v1/account/preferences',
      (_) => (200, {'incomeTrackingEnabled': false}),
    );
  });

  tearDown(() => cubit.close());

  test(
    'carrega planejamento, orçamento e receitas quando o controle está ligado',
    () async {
      api
        ..on(
          'GET /v1/account/preferences',
          (_) => (200, {'incomeTrackingEnabled': true}),
        )
        ..on('GET /v1/plans/2026-12', (_) => (200, planJson()))
        ..on('GET /v1/budgets/2026-12', (_) => (200, budgetJson()))
        ..on('GET /v1/incomes', (_) => (200, [incomeJson()]));

      await cubit.load();

      expect(cubit.state.status, PlanningStatus.loaded);
      expect(cubit.state.plan?.incomeCents, 500000);
      expect(cubit.state.budget?.amountCents, 400000);
      expect(cubit.state.incomeTracking, isTrue);
      expect(cubit.state.incomes.single.description, 'Salário');
      expect(api.requestsTo('GET /v1/incomes').single.queryParameters, {
        'month': '2026-12',
        'profile': 'PERSONAL',
      });
    },
  );

  test(
    'mês sem planejamento nem orçamento carrega vazio e não lista receitas',
    () async {
      await cubit.load();

      expect(cubit.state.status, PlanningStatus.loaded);
      expect(cubit.state.plan, isNull);
      expect(cubit.state.budget, isNull);
      expect(cubit.state.incomes, isEmpty);
      expect(api.requestsTo('GET /v1/incomes'), isEmpty);
    },
  );

  test('salvar o orçamento envia o valor e recarrega com aviso', () async {
    api.on('PUT /v1/budgets/2026-12', (_) => (200, budgetJson()));
    await cubit.load();

    await cubit.saveBudget(400000);

    expect(api.requestsTo('PUT /v1/budgets/2026-12').single.data, {
      'amountCents': 400000,
    });
    expect(cubit.state.message, 'Orçamento salvo.');
    expect(cubit.state.error, isFalse);
    expect(cubit.state.busy, isFalse);
    expect(api.requestsTo('GET /v1/plans/2026-12'), hasLength(2));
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

    await cubit.savePlan(PlanRequest((b) => b.incomeCents = 500000));

    expect(cubit.state.error, isTrue);
    expect(cubit.state.message, isNotNull);
    expect(cubit.state.busy, isFalse);
  });

  test('ligar o controle de receitas grava a preferência', () async {
    api.on(
      'PUT /v1/account/preferences',
      (_) => (200, {'incomeTrackingEnabled': true}),
    );
    await cubit.load();

    await cubit.setIncomeTracking(enabled: true);

    expect(api.requestsTo('PUT /v1/account/preferences').single.data, {
      'incomeTrackingEnabled': true,
    });
    expect(cubit.state.message, 'Controle de receitas ligado.');
  });

  test('se o recarregamento falha depois da ação, mantém o erro', () async {
    api.on('PUT /v1/budgets/2026-12', (_) => (200, budgetJson()));
    await cubit.load();
    api.offline('GET /v1/account/preferences');

    await cubit.saveBudget(400000);

    expect(cubit.state.status, PlanningStatus.failed);
    expect(cubit.state.error, isTrue);
    expect(cubit.state.message, isNot('Orçamento salvo.'));
    expect(cubit.state.busy, isFalse);
  });
}
