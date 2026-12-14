import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/api/api_failure.dart';
import 'package:spendly/core/auth/auth_repository.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../support/fake_api.dart';

const login = 'POST /v1/auth/login';
const refresh = 'POST /v1/auth/refresh';
const logout = 'POST /v1/auth/logout';
const account = 'GET /v1/account';

void main() {
  late FakeApi api;
  late MemoryTokenStore store;
  late AuthRepository repository;
  late List<User?> users;

  setUp(() {
    api = FakeApi();
    store = MemoryTokenStore();
    repository = fakeRepository(api, store);
    users = [];
    repository.userChanges.listen(users.add);
  });

  tearDown(() => repository.dispose());

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  group('restore', () {
    test('sem token guardado fica deslogado sem chamar a API', () async {
      await repository.restore();
      await flush();

      expect(users, [null]);
      expect(api.requests, isEmpty);
    });

    test('troca o refresh token guardado e entra com o usuário', () async {
      store.token = 'refresh-0';
      api.on(refresh, (_) => (200, tokensJson(refreshToken: 'refresh-1')));

      await repository.restore();
      await flush();

      expect(api.requestsTo(refresh).single.data, {
        'refreshToken': 'refresh-0',
      });
      expect(store.token, 'refresh-1');
      expect(users.single?.name, 'Gildo Cordeiro');
    });

    test('token recusado pela API limpa a sessão', () async {
      store.token = 'refresh-0';
      api.on(refresh, (_) => (401, problem(401, 'INVALID_REFRESH_TOKEN')));

      await repository.restore();
      await flush();

      expect(store.token, isNull);
      expect(users, [null]);
    });

    test('sem rede mantém o token e lança NetworkFailure', () async {
      store.token = 'refresh-0';
      api.offline(refresh);

      await expectLater(repository.restore(), throwsA(isA<NetworkFailure>()));
      expect(store.token, 'refresh-0');
    });
  });

  test('signIn envia o nome do aparelho e guarda o refresh token', () async {
    api.on(login, (_) => (200, tokensJson()));

    await repository.signIn(email: 'gildo@example.com', password: 'segredo123');
    await flush();

    expect(api.requestsTo(login).single.data, {
      'email': 'gildo@example.com',
      'password': 'segredo123',
      'deviceName': 'App Android',
    });
    expect(store.token, 'refresh-1');
    expect(users.single?.email, 'gildo@example.com');
  });

  test('signIn com senha errada traz a mensagem da API', () async {
    api.on(
      login,
      (_) => (
        401,
        problem(401, 'INVALID_CREDENTIALS', 'E-mail ou senha incorretos.'),
      ),
    );

    await expectLater(
      repository.signIn(email: 'gildo@example.com', password: 'errada'),
      throwsA(
        isA<UnauthorizedFailure>().having(
          (failure) => failure.message,
          'message',
          'E-mail ou senha incorretos.',
        ),
      ),
    );
    expect(store.token, isNull);
  });

  group('authorized', () {
    setUp(() async {
      api.on(login, (_) => (200, tokensJson()));
      await repository.signIn(email: 'gildo@example.com', password: 'x');
    });

    test('manda o access token no cabeçalho', () async {
      api.on(account, (_) => (200, userJson()));

      await repository.reloadAccount();

      expect(
        api.requestsTo(account).single.headers['Authorization'],
        'Bearer access-1',
      );
    });

    test('em 401 renova a sessão e repete uma vez', () async {
      var calls = 0;
      api.on(account, (request) {
        calls++;
        return request.headers['Authorization'] == 'Bearer access-2'
            ? (200, userJson(name: 'Gildo C.'))
            : (401, problem(401, 'UNAUTHORIZED'));
      });
      api.on(
        refresh,
        (_) => (
          200,
          tokensJson(accessToken: 'access-2', refreshToken: 'refresh-2'),
        ),
      );

      final user = await repository.reloadAccount();

      expect(calls, 2);
      expect(user.name, 'Gildo C.');
      expect(store.token, 'refresh-2');
    });

    test('renova antes de usar um token a menos de 30 s de vencer', () async {
      final nearExpiry = fakeRepository(
        api,
        store,
        now: () => DateTime.utc(2026, 12, 14, 12, 14, 45),
      );
      await nearExpiry.signIn(email: 'gildo@example.com', password: 'x');
      api.on(
        refresh,
        (_) => (200, tokensJson(accessToken: 'access-2', refreshToken: 'r2')),
      );
      api.on(account, (_) => (200, userJson()));

      await nearExpiry.reloadAccount();

      expect(api.requestsTo(refresh), hasLength(1));
      expect(
        api.requestsTo(account).single.headers['Authorization'],
        'Bearer access-2',
      );
      await nearExpiry.dispose();
    });

    test('chamadas simultâneas esperam um único refresh', () async {
      final expired = fakeRepository(
        api,
        store,
        now: () => DateTime.utc(2026, 12, 14, 13),
      );
      await expired.signIn(email: 'gildo@example.com', password: 'x');
      final release = Completer<void>();
      api.on(refresh, (_) async {
        await release.future;
        return (200, tokensJson(accessToken: 'access-2', refreshToken: 'r2'));
      });
      api.on(account, (_) => (200, userJson()));

      final calls = [expired.reloadAccount(), expired.reloadAccount()];
      await flush();
      release.complete();
      await Future.wait(calls);

      expect(api.requestsTo(refresh), hasLength(1));
      expect(
        api.requestsTo(account).map((r) => r.headers['Authorization']),
        everyElement('Bearer access-2'),
      );
      await expired.dispose();
    });

    test('refresh recusado encerra a sessão', () async {
      api.on(account, (_) => (401, problem(401, 'UNAUTHORIZED')));
      api.on(refresh, (_) => (401, problem(401, 'INVALID_REFRESH_TOKEN')));

      await expectLater(
        repository.reloadAccount(),
        throwsA(isA<UnauthorizedFailure>()),
      );
      await flush();

      expect(store.token, isNull);
      expect(users.last, isNull);
    });
  });

  group('signOut', () {
    test('resposta que chega depois do logout não reabre a sessão', () async {
      api.on(login, (_) => (200, tokensJson()));
      api.on(logout, (_) => (204, null));
      await repository.signIn(email: 'gildo@example.com', password: 'x');
      final release = Completer<void>();
      api.on(account, (_) async {
        await release.future;
        return (200, userJson());
      });

      final reload = repository.reloadAccount();
      await flush();
      await repository.signOut();
      release.complete();

      await expectLater(reload, throwsA(isA<UnauthorizedFailure>()));
      await flush();
      expect(users.last, isNull);
      expect(store.token, isNull);
    });

    test('refresh em andamento no logout não grava token novo', () async {
      store.token = 'refresh-0';
      api.on(logout, (_) => (204, null));
      final release = Completer<void>();
      api.on(refresh, (_) async {
        await release.future;
        return (200, tokensJson(refreshToken: 'refresh-1'));
      });

      final restore = repository.restore();
      await flush();
      final signOut = repository.signOut();
      release.complete();
      await Future.wait([restore, signOut]);
      await flush();

      expect(store.token, isNull);
      expect(users.whereType<Object>(), isEmpty);
      expect(api.requestsTo(logout).single.data, {'refreshToken': 'refresh-0'});
    });

    test('limpa o aparelho e revoga a sessão na API', () async {
      store.token = 'refresh-0';
      api.on(logout, (_) => (204, null));

      await repository.signOut();
      await flush();

      expect(store.token, isNull);
      expect(users, [null]);
      expect(api.requestsTo(logout).single.data, {'refreshToken': 'refresh-0'});
    });

    test('sem rede ainda sai no aparelho', () async {
      store.token = 'refresh-0';
      api.offline(logout);

      await repository.signOut();
      await flush();

      expect(store.token, isNull);
      expect(users, [null]);
    });
  });
}
