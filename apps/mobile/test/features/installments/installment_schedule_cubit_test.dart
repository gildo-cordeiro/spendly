import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/installments/installment_schedule_cubit.dart';

import '../../support/fake_api.dart';

const route = 'GET /v1/installments/schedule';

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
  });

  blocTest<InstallmentScheduleCubit, InstallmentScheduleState>(
    'carrega a agenda e seleciona o primeiro mês em que compras acabam',
    setUp: () => api.on(route, (_) => (200, installmentScheduleJson())),
    build: () => InstallmentScheduleCubit(repository),
    act: (cubit) => cubit.load(),
    skip: 1,
    expect: () => [
      isA<InstallmentScheduleState>()
          .having((s) => s.status, 'status', InstallmentScheduleStatus.loaded)
          .having((s) => s.selectedMonth, 'mês', '2027-02')
          .having((s) => s.selected?.endingCents, 'acabam', 20000),
    ],
    verify: (_) {
      final request = api.requestsTo(route).single;
      expect(request.queryParameters['months'], 12);
      expect(request.queryParameters['profile'], 'PERSONAL');
    },
  );

  blocTest<InstallmentScheduleCubit, InstallmentScheduleState>(
    'Tudo pede a agenda sem limite de meses',
    setUp: () => api.on(route, (_) => (200, installmentScheduleJson())),
    build: () => InstallmentScheduleCubit(repository),
    act: (cubit) => cubit.load(range: ScheduleRange.all),
    verify: (_) => expect(
      api.requestsTo(route).single.queryParameters,
      isNot(contains('months')),
    ),
  );

  blocTest<InstallmentScheduleCubit, InstallmentScheduleState>(
    'escolher um mês só troca a seleção',
    setUp: () => api.on(route, (_) => (200, installmentScheduleJson())),
    build: () => InstallmentScheduleCubit(repository),
    act: (cubit) async {
      await cubit.load();
      cubit.select('2027-01');
    },
    skip: 2,
    expect: () => [
      isA<InstallmentScheduleState>().having(
        (s) => s.selected?.month,
        'mês',
        '2027-01',
      ),
    ],
  );

  blocTest<InstallmentScheduleCubit, InstallmentScheduleState>(
    'falha mostra a mensagem da API',
    setUp: () => api.offline(route),
    build: () => InstallmentScheduleCubit(repository),
    act: (cubit) => cubit.load(),
    skip: 1,
    expect: () => [
      isA<InstallmentScheduleState>()
          .having((s) => s.status, 'status', InstallmentScheduleStatus.failed)
          .having((s) => s.message, 'mensagem', isNotNull),
    ],
  );
}
