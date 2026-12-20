import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/core/shared_account/shared_account_repository.dart';
import 'package:spendly/features/shared_account/accept_invitation_cubit.dart';
import 'package:spendly/features/shared_account/profile_cubit.dart';
import 'package:spendly/features/shared_account/shared_account_cubit.dart';

import '../../support/fake_api.dart';

const account = 'GET /v1/shared-account';
const invitations = 'GET /v1/shared-account/invitations';
const inspect = 'POST /v1/shared-account/invitations/inspect';
const accept = 'POST /v1/shared-account/invitations/accept';

Map<String, Object?> accountJson() => {
  'id': 'a0000000-0000-4000-8000-000000000001',
  'name': 'Casa',
  'createdAt': '2026-12-20T10:00:00Z',
  'members': [
    {
      'userId': '6f1c9a52-1d2b-4b7e-9f1e-0a6c2c1d3e4f',
      'name': 'Gildo',
      'joinedAt': '2026-12-20T10:00:00Z',
    },
  ],
};

Map<String, Object?> invitationJson(String status) => {
  'id': 'b0000000-0000-4000-8000-000000000001',
  'email': 'alex@exemplo.com',
  'status': status,
  'createdAt': '2026-12-20T10:00:00Z',
  'expiresAt': '2026-12-27T10:00:00Z',
};

void main() {
  late FakeApi api;
  late SharedAccountRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = SharedAccountRepository(await signedInRepository(api));
  });

  blocTest<SharedAccountCubit, SharedAccountState>(
    'carrega a conta e só os convites pendentes',
    setUp: () {
      api
        ..on(account, (_) => (200, accountJson()))
        ..on(
          invitations,
          (_) => (200, [invitationJson('PENDING'), invitationJson('CANCELED')]),
        );
    },
    build: () => SharedAccountCubit(repository),
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      expect(cubit.state.account?.members.length, 1);
      expect(cubit.state.pending.single.email, 'alex@exemplo.com');
    },
  );

  blocTest<SharedAccountCubit, SharedAccountState>(
    'sair da conta limpa o estado',
    setUp: () {
      api
        ..on(account, (_) => (200, accountJson()))
        ..on(invitations, (_) => (200, <Object>[]))
        ..on('DELETE /v1/shared-account/membership', (_) => (204, null));
    },
    build: () => SharedAccountCubit(repository),
    act: (cubit) async {
      await cubit.load();
      expect(await cubit.leave(), isTrue);
    },
    verify: (cubit) => expect(cubit.state.account, isNull),
  );

  blocTest<AcceptInvitationCubit, AcceptInvitationState>(
    'aceita o convite colando o link inteiro',
    setUp: () {
      api
        ..on(
          inspect,
          (_) => (
            200,
            {
              'accountName': 'Casa',
              'invitedByName': 'Gildo',
              'expiresAt': '2026-12-27T10:00:00Z',
            },
          ),
        )
        ..on(accept, (_) => (200, accountJson()));
    },
    build: () => AcceptInvitationCubit(repository),
    act: (cubit) async {
      await cubit.inspect('https://spendly.app/convite?token=abc123');
      await cubit.accept();
    },
    verify: (cubit) {
      expect(cubit.state.step, AcceptStep.accepted);
      expect(api.requestsTo(inspect).single.data, {'token': 'abc123'});
      expect(api.requestsTo(accept).single.data, {'token': 'abc123'});
    },
  );

  blocTest<AcceptInvitationCubit, AcceptInvitationState>(
    'convite inválido mostra o erro e continua pedindo o código',
    setUp: () => api.on(
      inspect,
      (_) => (404, problem(404, 'INVALID_INVITATION', 'Convite inválido.')),
    ),
    build: () => AcceptInvitationCubit(repository),
    act: (cubit) => cubit.inspect('xyz'),
    verify: (cubit) {
      expect(cubit.state.step, AcceptStep.enterToken);
      expect(cubit.state.message, isNotNull);
    },
  );

  test(
    'fechar o ProfileCubit devolve o repositório ao perfil pessoal',
    () async {
      api
        ..on(account, (_) => (200, accountJson()))
        ..on('GET /v1/summaries/2026-12', (_) => (200, summaryJson()));
      final auth = await signedInRepository(api);
      final expenses = ExpenseRepository(auth);
      final cubit = ProfileCubit(SharedAccountRepository(auth), expenses);
      await cubit.load(selectCouple: true);
      expect(expenses.profile, 'COUPLE');

      await cubit.close();

      expect(expenses.profile, 'PERSONAL');
    },
  );
}
