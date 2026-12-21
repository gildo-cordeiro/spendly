import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/auth/submission_state.dart';
import 'package:spendly/features/cards/card_form_cubit.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../support/fake_api.dart';

const cardId = 'd0000000-0000-4000-8000-000000000001';

final request = CardRequest(
  (b) => b
    ..name = 'Nubank'
    ..brand = CardRequestBrandEnum.MASTERCARD
    ..color = '#5275D8'
    ..closingDay = 25
    ..dueDay = 5,
);

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
  });

  blocTest<CardFormCubit, SubmissionState>(
    'edita o cartão existente',
    setUp: () => api.on('PUT /v1/cards/$cardId', (_) => (200, cardJson())),
    build: () => CardFormCubit(repository, cardId: cardId),
    act: (cubit) => cubit.save(request),
    expect: () => [
      const SubmissionState.submitting(),
      const SubmissionState.succeeded('Cartão salvo.'),
    ],
  );

  blocTest<CardFormCubit, SubmissionState>(
    'nome repetido vira erro no campo nome',
    setUp: () => api.on(
      'POST /v1/cards',
      (_) => (
        409,
        {
          'type': 'about:blank',
          'title': 'Cartão já existe',
          'status': 409,
          'detail': 'Já existe um cartão ativo com este nome.',
          'code': 'CARD_NAME_TAKEN',
        },
      ),
    ),
    build: () => CardFormCubit(repository),
    act: (cubit) => cubit.save(request),
    verify: (cubit) {
      expect(cubit.state.status, SubmissionStatus.failed);
      expect(
        cubit.state.fieldErrors['name'],
        'Já existe um cartão ativo com este nome.',
      );
    },
  );
}
