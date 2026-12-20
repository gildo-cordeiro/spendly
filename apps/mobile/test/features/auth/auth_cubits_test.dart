import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/auth/auth_repository.dart';
import 'package:spendly/features/auth/email_verification_cubit.dart';
import 'package:spendly/features/auth/forgot_password_cubit.dart';
import 'package:spendly/features/auth/reset_password_cubit.dart';
import 'package:spendly/features/auth/reset_token.dart';
import 'package:spendly/features/auth/login_cubit.dart';
import 'package:spendly/features/auth/register_cubit.dart';
import 'package:spendly/features/auth/session_cubit.dart';
import 'package:spendly/features/auth/submission_state.dart';

import '../../support/fake_api.dart';

const login = 'POST /v1/auth/login';
const register = 'POST /v1/auth/register';
const refresh = 'POST /v1/auth/refresh';
const resend = 'POST /v1/auth/email-verification/resend';
const account = 'GET /v1/account';
const resetRequest = 'POST /v1/auth/password-reset/request';
const resetConfirm = 'POST /v1/auth/password-reset/confirm';

void main() {
  late FakeApi api;
  late MemoryTokenStore store;
  late AuthRepository repository;

  setUp(() {
    api = FakeApi();
    store = MemoryTokenStore();
    repository = fakeRepository(api, store);
  });

  group('SessionCubit', () {
    blocTest<SessionCubit, SessionState>(
      'restaura a sessão guardada',
      setUp: () {
        store.token = 'refresh-0';
        api.on(refresh, (_) => (200, tokensJson()));
      },
      build: () => SessionCubit(repository),
      act: (cubit) => cubit.restore(),
      expect: () => [const SessionRestoring(), isA<SignedIn>()],
    );

    blocTest<SessionCubit, SessionState>(
      'sem rede fica indisponível em vez de deslogar',
      setUp: () {
        store.token = 'refresh-0';
        api.offline(refresh);
      },
      build: () => SessionCubit(repository),
      seed: () => const SignedOut(),
      act: (cubit) => cubit.restore(),
      expect: () => [const SessionRestoring(), isA<SessionUnavailable>()],
      verify: (_) => expect(store.token, 'refresh-0'),
    );

    blocTest<SessionCubit, SessionState>(
      'segue o login feito em outra tela',
      setUp: () => api.on(login, (_) => (200, tokensJson())),
      build: () => SessionCubit(repository),
      act: (_) => repository.signIn(email: 'gildo@example.com', password: 'x'),
      expect: () => [
        isA<SignedIn>().having((s) => s.user.name, 'name', 'Gildo Cordeiro'),
      ],
    );
  });

  group('LoginCubit', () {
    blocTest<LoginCubit, SubmissionState>(
      'mostra o erro de credenciais da API',
      setUp: () => api.on(
        login,
        (_) => (
          401,
          problem(401, 'INVALID_CREDENTIALS', 'E-mail ou senha incorretos.'),
        ),
      ),
      build: () => LoginCubit(repository),
      act: (cubit) => cubit.submit(email: 'gildo@example.com', password: 'x'),
      expect: () => [
        const SubmissionState.submitting(),
        const SubmissionState(
          status: SubmissionStatus.failed,
          message: 'E-mail ou senha incorretos.',
        ),
      ],
    );
  });

  group('RegisterCubit', () {
    blocTest<RegisterCubit, SubmissionState>(
      'e-mail já cadastrado vira erro do campo',
      setUp: () => api.on(
        register,
        (_) => (
          409,
          problem(
            409,
            'EMAIL_ALREADY_REGISTERED',
            'Já existe uma conta com este e-mail.',
          ),
        ),
      ),
      build: () => RegisterCubit(repository),
      act: (cubit) => cubit.submit(
        name: 'Gildo',
        email: 'gildo@example.com',
        password: 'segredo123',
      ),
      expect: () => [
        const SubmissionState.submitting(),
        const SubmissionState(
          status: SubmissionStatus.failed,
          fieldErrors: {'email': 'Já existe uma conta com este e-mail.'},
        ),
      ],
    );

    blocTest<RegisterCubit, SubmissionState>(
      'validação da API separa erros por campo',
      setUp: () => api.on(
        register,
        (_) => (
          400,
          {
            ...problem(400, 'VALIDATION_FAILED', 'Dados inválidos.'),
            'errors': [
              {'field': 'password', 'message': 'tamanho mínimo 8'},
            ],
          },
        ),
      ),
      build: () => RegisterCubit(repository),
      act: (cubit) =>
          cubit.submit(name: 'Gildo', email: 'g@example.com', password: 'x'),
      expect: () => [
        const SubmissionState.submitting(),
        const SubmissionState(
          status: SubmissionStatus.failed,
          message: 'Dados inválidos.',
          fieldErrors: {'password': 'tamanho mínimo 8'},
        ),
      ],
    );

    blocTest<RegisterCubit, SubmissionState>(
      'cria a conta e já entra',
      setUp: () {
        api.on(register, (_) => (201, userJson(emailVerified: false)));
        api.on(login, (_) => (200, tokensJson()));
      },
      build: () => RegisterCubit(repository),
      act: (cubit) => cubit.submit(
        name: 'Gildo',
        email: 'gildo@example.com',
        password: 'segredo123',
      ),
      expect: () => [
        const SubmissionState.submitting(),
        const SubmissionState.succeeded(),
      ],
      verify: (_) => expect(store.token, 'refresh-1'),
    );

    blocTest<RegisterCubit, SubmissionState>(
      'se o login automático falhar, avisa para entrar',
      setUp: () {
        api.on(register, (_) => (201, userJson(emailVerified: false)));
        api.offline(login);
      },
      build: () => RegisterCubit(repository),
      act: (cubit) => cubit.submit(
        name: 'Gildo',
        email: 'gildo@example.com',
        password: 'segredo123',
      ),
      expect: () => [
        const SubmissionState.submitting(),
        const SubmissionState.succeeded(RegisterCubit.accountCreatedNotice),
      ],
    );
  });

  group('ForgotPasswordCubit', () {
    blocTest<ForgotPasswordCubit, SubmissionState>(
      'pede o link e mostra o aviso neutro',
      setUp: () => api.on(resetRequest, (_) => (202, null)),
      build: () => ForgotPasswordCubit(repository),
      act: (cubit) => cubit.submit('gildo@example.com'),
      expect: () => [
        const SubmissionState.submitting(),
        const SubmissionState.succeeded(ForgotPasswordCubit.requestedNotice),
      ],
      verify: (_) => expect(api.requestsTo(resetRequest).single.data, {
        'email': 'gildo@example.com',
      }),
    );

    blocTest<ForgotPasswordCubit, SubmissionState>(
      'sem rede mostra o erro',
      setUp: () => api.offline(resetRequest),
      build: () => ForgotPasswordCubit(repository),
      act: (cubit) => cubit.submit('gildo@example.com'),
      expect: () => [
        const SubmissionState.submitting(),
        isA<SubmissionState>().having(
          (s) => s.status,
          'status',
          SubmissionStatus.failed,
        ),
      ],
    );
  });

  group('ResetPasswordCubit', () {
    blocTest<ResetPasswordCubit, SubmissionState>(
      'redefine a senha com o token extraído do link',
      setUp: () => api.on(resetConfirm, (_) => (204, null)),
      build: () => ResetPasswordCubit(repository),
      act: (cubit) => cubit.submit(
        linkOrCode: ' https://spendly.example/redefinir-senha?token=abc123 ',
        newPassword: 'nova-senha-1',
      ),
      expect: () => [
        const SubmissionState.submitting(),
        const SubmissionState.succeeded(ResetPasswordCubit.resetNotice),
      ],
      verify: (_) => expect(api.requestsTo(resetConfirm).single.data, {
        'token': 'abc123',
        'newPassword': 'nova-senha-1',
      }),
    );

    blocTest<ResetPasswordCubit, SubmissionState>(
      'token inválido mostra a mensagem da API',
      setUp: () => api.on(
        resetConfirm,
        (_) => (400, problem(400, 'INVALID_PASSWORD_RESET_TOKEN')),
      ),
      build: () => ResetPasswordCubit(repository),
      act: (cubit) => cubit.submit(linkOrCode: 'velho', newPassword: 'x' * 8),
      expect: () => [
        const SubmissionState.submitting(),
        isA<SubmissionState>()
            .having((s) => s.status, 'status', SubmissionStatus.failed)
            .having((s) => s.message, 'message', isNotEmpty),
      ],
    );
  });

  group('extractResetToken', () {
    test('aceita só o código', () => expect(extractResetToken(' abc '), 'abc'));

    test(
      'ignora link sem token',
      () => expect(
        extractResetToken('https://x.example/redefinir-senha'),
        'https://x.example/redefinir-senha',
      ),
    );
  });

  group('EmailVerificationCubit', () {
    setUp(() async {
      api.on(login, (_) => (200, tokensJson()));
      await repository.signIn(email: 'gildo@example.com', password: 'x');
    });

    blocTest<EmailVerificationCubit, SubmissionState>(
      'reenvia o e-mail de verificação',
      setUp: () => api.on(resend, (_) => (202, null)),
      build: () => EmailVerificationCubit(repository),
      act: (cubit) => cubit.resend('gildo@example.com'),
      expect: () => [
        const SubmissionState.submitting(),
        const SubmissionState.succeeded(
          'Enviamos um novo link para gildo@example.com.',
        ),
      ],
    );

    blocTest<EmailVerificationCubit, SubmissionState>(
      'avisa quando o e-mail ainda não foi confirmado',
      setUp: () =>
          api.on(account, (_) => (200, userJson(emailVerified: false))),
      build: () => EmailVerificationCubit(repository),
      act: (cubit) => cubit.check(),
      expect: () => [
        const SubmissionState.submitting(),
        const SubmissionState.succeeded(
          EmailVerificationCubit.stillPendingNotice,
        ),
      ],
    );
  });
}
