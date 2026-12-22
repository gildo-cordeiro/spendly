import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/auth/submission_state.dart';
import 'package:spendly/features/expenses/expense_form_cubit.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../support/fake_api.dart';

const categories = 'GET /v1/categories';
const create = 'POST /v1/expenses';
const expenseId = 'e0000000-0000-4000-8000-000000000001';
const update = 'PUT /v1/expenses/$expenseId';

final request = ExpenseRequest(
  (b) => b
    ..description = 'Mercado'
    ..amountCents = 12990
    ..categoryId = 'c0000000-0000-4000-8000-000000000001'
    ..paymentMethod = ExpenseRequestPaymentMethodEnum.CREDIT
    ..date = Date(2026, 12, 10)
    ..installmentCount = 3,
);

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
  });

  blocTest<ExpenseFormCubit, ExpenseFormState>(
    'carrega as categorias',
    setUp: () => api
      ..on(categories, (_) => (200, [categoryJson()]))
      ..on('GET /v1/cards', (_) => (200, [cardJson()])),
    build: () => ExpenseFormCubit(repository),
    act: (cubit) => cubit.loadCategories(),
    expect: () => [
      const ExpenseFormState(),
      isA<ExpenseFormState>().having(
        (s) => s.categories?.single.name,
        'categoria',
        'Alimentação',
      ),
      isA<ExpenseFormState>().having(
        (s) => s.cards?.single.name,
        'cartão',
        'Nubank',
      ),
    ],
  );

  blocTest<ExpenseFormCubit, ExpenseFormState>(
    'carrega os cartões junto com as categorias e segue sem eles se falharem',
    setUp: () => api
      ..on(categories, (_) => (200, [categoryJson()]))
      ..on('GET /v1/cards', (_) => (500, <String, Object?>{})),
    build: () => ExpenseFormCubit(repository),
    act: (cubit) => cubit.loadCategories(),
    verify: (cubit) {
      expect(cubit.state.categories, hasLength(1));
      expect(cubit.state.cards, isNull);
      expect(cubit.state.cardsFailed, isTrue);
    },
  );

  blocTest<ExpenseFormCubit, ExpenseFormState>(
    'recarrega só os cartões depois de cadastrar um',
    setUp: () => api.on('GET /v1/cards', (_) => (200, [cardJson()])),
    build: () => ExpenseFormCubit(repository),
    act: (cubit) => cubit.loadCards(),
    verify: (cubit) {
      expect(cubit.state.cards?.single.name, 'Nubank');
      expect(cubit.state.cardsFailed, isFalse);
      expect(cubit.state.categories, isNull);
    },
  );

  blocTest<ExpenseFormCubit, ExpenseFormState>(
    'cria a despesa com os campos do formulário',
    setUp: () => api.on(create, (_) => (201, expenseJson())),
    build: () => ExpenseFormCubit(repository),
    act: (cubit) => cubit.submit(request),
    expect: () => [
      const ExpenseFormState(submission: SubmissionState.submitting()),
      const ExpenseFormState(
        submission: SubmissionState.succeeded('Despesa salva.'),
      ),
    ],
    verify: (_) => expect(api.requestsTo(create).single.data, {
      'amountCents': 12990,
      'categoryId': 'c0000000-0000-4000-8000-000000000001',
      'date': '2026-12-10',
      'description': 'Mercado',
      'installmentCount': 3,
      'paymentMethod': 'CREDIT',
    }),
  );

  blocTest<ExpenseFormCubit, ExpenseFormState>(
    'edita pelo id da despesa',
    setUp: () => api.on(update, (_) => (200, expenseJson())),
    build: () => ExpenseFormCubit(repository, expenseId: expenseId),
    act: (cubit) => cubit.submit(request),
    verify: (_) => expect(api.requestsTo(update), hasLength(1)),
  );

  blocTest<ExpenseFormCubit, ExpenseFormState>(
    'erros de validação da API vão para os campos',
    setUp: () => api.on(
      create,
      (_) => (
        400,
        {
          ...problem(400, 'VALIDATION_FAILED', 'Dados inválidos.'),
          'errors': [
            {'field': 'installmentCount', 'message': 'deve ser no máximo 60'},
          ],
        },
      ),
    ),
    build: () => ExpenseFormCubit(repository),
    act: (cubit) => cubit.submit(request),
    expect: () => [
      const ExpenseFormState(submission: SubmissionState.submitting()),
      const ExpenseFormState(
        submission: SubmissionState(
          status: SubmissionStatus.failed,
          message: 'Dados inválidos.',
          fieldErrors: {'installmentCount': 'deve ser no máximo 60'},
        ),
      ),
    ],
  );
}
