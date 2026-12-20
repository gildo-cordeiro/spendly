import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/api/api_failure.dart';
import 'package:spendly/core/date/reference_month.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/summary/summary_cubit.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../support/fake_api.dart';

const december = ReferenceMonth(2026, 12);
const january = ReferenceMonth(2027, 1);
const decemberSummary = 'GET /v1/summaries/2026-12';
const januarySummary = 'GET /v1/summaries/2027-01';
const expenseId = 'e0000000-0000-4000-8000-000000000001';

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
  });

  blocTest<SummaryCubit, SummaryState>(
    'carrega o resumo do mês pedido',
    setUp: () => api.on(decemberSummary, (_) => (200, summaryJson())),
    build: () => SummaryCubit(repository, december),
    act: (cubit) => cubit.load(),
    expect: () => [
      const SummaryState(month: december),
      isA<SummaryState>()
          .having((s) => s.status, 'status', SummaryStatus.loaded)
          .having((s) => s.summary?.totalCents, 'total', 42990),
    ],
    verify: (_) => expect(
      api.requestsTo(decemberSummary).single.queryParameters,
      isNot(contains('scope')),
    ),
  );

  blocTest<SummaryCubit, SummaryState>(
    'sem rede mostra o erro',
    setUp: () => api.offline(decemberSummary),
    build: () => SummaryCubit(repository, december),
    act: (cubit) => cubit.load(),
    expect: () => [
      const SummaryState(month: december),
      SummaryState(
        month: december,
        status: SummaryStatus.failed,
        message: const NetworkFailure().message,
      ),
    ],
  );

  blocTest<SummaryCubit, SummaryState>(
    'filtra por tipo na API',
    setUp: () => api.on(decemberSummary, (_) => (200, summaryJson())),
    build: () => SummaryCubit(repository, december),
    act: (cubit) => cubit.selectScope('SHARED'),
    expect: () => [
      const SummaryState(month: december, scope: 'SHARED'),
      isA<SummaryState>()
          .having((s) => s.status, 'status', SummaryStatus.loaded)
          .having((s) => s.scope, 'scope', 'SHARED'),
    ],
    verify: (_) => expect(
      api.requestsTo(decemberSummary).single.queryParameters['scope'],
      'SHARED',
    ),
  );

  blocTest<SummaryCubit, SummaryState>(
    'ignora a resposta de um mês que já foi trocado',
    setUp: () => api
      ..on(decemberSummary, (_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return (200, summaryJson());
      })
      ..on(januarySummary, (_) => (200, summaryJson(month: '2027-01'))),
    build: () => SummaryCubit(repository, december),
    act: (cubit) async {
      final first = cubit.load();
      await cubit.load(january);
      await first;
    },
    expect: () => [
      const SummaryState(month: december),
      const SummaryState(month: january),
      isA<SummaryState>()
          .having((s) => s.month, 'month', january)
          .having((s) => s.summary?.month, 'summary', '2027-01'),
    ],
  );

  blocTest<SummaryCubit, SummaryState>(
    'recarrega quando uma despesa muda',
    setUp: () => api
      ..on(decemberSummary, (_) => (200, summaryJson()))
      ..on('DELETE /v1/expenses/$expenseId', (_) => (204, null)),
    build: () => SummaryCubit(repository, december),
    act: (cubit) async {
      await cubit.load();
      await repository.delete(expenseId);
    },
    wait: const Duration(milliseconds: 50),
    skip: 2,
    expect: () => [
      isA<SummaryState>()
          .having((s) => s.status, 'status', SummaryStatus.loading)
          .having((s) => s.summary, 'summary', isA<MonthlySummary>()),
      isA<SummaryState>().having(
        (s) => s.status,
        'status',
        SummaryStatus.loaded,
      ),
    ],
    verify: (_) => expect(api.requestsTo(decemberSummary), hasLength(2)),
  );
}
