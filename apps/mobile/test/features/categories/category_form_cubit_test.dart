import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/auth/submission_state.dart';
import 'package:spendly/features/categories/category_form_cubit.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../support/fake_api.dart';

const categoryId = 'c0000000-0000-4000-8000-000000000001';
const targetId = 'c0000000-0000-4000-8000-000000000002';
const create = 'POST /v1/categories';
const update = 'PUT /v1/categories/$categoryId';
const archive = 'POST /v1/categories/$categoryId/archive';
const unarchive = 'POST /v1/categories/$categoryId/unarchive';
const delete = 'DELETE /v1/categories/$categoryId';

final request = CategoryRequest(
  (b) => b
    ..name = 'Mercado'
    ..color = '#2E9E6B'
    ..icon = 'shopping_cart'
    ..budgetGroup = CategoryRequestBudgetGroupEnum.NEEDS,
);

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
  });

  blocTest<CategoryFormCubit, CategoryFormState>(
    'cria a categoria com nome, cor, ícone e grupo',
    setUp: () => api.on(create, (_) => (201, categoryJson())),
    build: () => CategoryFormCubit(repository),
    act: (cubit) => cubit.save(request),
    expect: () => [
      const CategoryFormState(submission: SubmissionState.submitting()),
      const CategoryFormState(
        submission: SubmissionState.succeeded('Categoria salva.'),
      ),
    ],
    verify: (_) => expect(api.requestsTo(create).single.data, {
      'budgetGroup': 'NEEDS',
      'color': '#2E9E6B',
      'icon': 'shopping_cart',
      'name': 'Mercado',
    }),
  );

  blocTest<CategoryFormCubit, CategoryFormState>(
    'edita pelo id da categoria',
    setUp: () => api.on(update, (_) => (200, categoryJson())),
    build: () => CategoryFormCubit(repository, categoryId: categoryId),
    act: (cubit) => cubit.save(request),
    verify: (_) => expect(api.requestsTo(update), hasLength(1)),
  );

  blocTest<CategoryFormCubit, CategoryFormState>(
    'mostra o nome repetido como erro do campo',
    setUp: () => api.on(
      create,
      (_) => (
        409,
        problem(409, 'CATEGORY_NAME_TAKEN', 'Já existe uma categoria ativa.'),
      ),
    ),
    build: () => CategoryFormCubit(repository),
    act: (cubit) => cubit.save(request),
    skip: 1,
    expect: () => [
      isA<CategoryFormState>()
          .having((s) => s.submission.status, 'status', SubmissionStatus.failed)
          .having(
            (s) => s.submission.message,
            'mensagem',
            'Já existe uma categoria ativa.',
          ),
    ],
  );

  blocTest<CategoryFormCubit, CategoryFormState>(
    'arquiva e reativa',
    setUp: () {
      api
        ..on(archive, (_) => (200, categoryJson(archived: true)))
        ..on(unarchive, (_) => (200, categoryJson()));
    },
    build: () => CategoryFormCubit(repository, categoryId: categoryId),
    act: (cubit) async {
      await cubit.setArchived(archived: true);
      await cubit.setArchived(archived: false);
    },
    expect: () => [
      const CategoryFormState(submission: SubmissionState.submitting()),
      const CategoryFormState(
        submission: SubmissionState.succeeded('Categoria arquivada.'),
      ),
      const CategoryFormState(submission: SubmissionState.submitting()),
      const CategoryFormState(
        submission: SubmissionState.succeeded('Categoria reativada.'),
      ),
    ],
  );

  blocTest<CategoryFormCubit, CategoryFormState>(
    'avisa quando a categoria tem despesas',
    setUp: () => api.on(delete, (_) => (409, problem(409, 'CATEGORY_IN_USE'))),
    build: () => CategoryFormCubit(repository, categoryId: categoryId),
    act: (cubit) => cubit.delete(),
    expect: () => [
      const CategoryFormState(submission: SubmissionState.submitting()),
      const CategoryFormState(inUse: true),
    ],
  );

  blocTest<CategoryFormCubit, CategoryFormState>(
    'exclui movendo as despesas para outra categoria',
    setUp: () => api.on(delete, (_) => (204, null)),
    build: () => CategoryFormCubit(repository, categoryId: categoryId),
    act: (cubit) => cubit.delete(moveExpensesTo: targetId),
    skip: 1,
    expect: () => [
      const CategoryFormState(
        submission: SubmissionState.succeeded(
          'Despesas movidas e categoria excluída.',
        ),
      ),
    ],
    verify: (_) => expect(
      api.requestsTo(delete).single.queryParameters['moveExpensesTo'],
      targetId,
    ),
  );
}
