import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/session.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';

import '../support/fake_backend.dart';
import '../support/memory_session_store.dart';
import '../support/test_container.dart';

const email = 'an@example.com';

(AuthRepository, Session Function(), MemorySessionStore) create(
  FakeBackend backend, {
  String? token,
}) {
  final store = MemorySessionStore(token);
  final container = testContainer(backend: backend, store: store);
  return (
    container.read(authRepositoryProvider.notifier),
    () => container.read(authRepositoryProvider),
    store,
  );
}

ResponseBody profile(RequestOptions request) => json({
  'status': true,
  'data': {'email': email, 'name': 'An', 'image': ''},
});

void main() {
  test('starts logged out without a stored token', () async {
    final (auth, session, _) = create(FakeBackend());
    await auth.restore();
    expect(session().isLoggedIn, isFalse);
    expect(session().expired, isFalse);
  });

  test('login stores the token, authorises requests, loads the name', () async {
    final token = fakeToken(email);
    final backend = FakeBackend({
      'login': (_) => json({'status': true, 'token': token}),
      'getDataUser': profile,
    });
    final (auth, session, store) = create(backend);
    await auth.login(email: ' $email ', password: 'irrelevant');

    expect(session().user?.name, 'An');
    expect(store.token, token);
    expect(bodyOf(backend.requests.first)['email'], email);
    expect(backend.requests.last.headers['Authorization'], 'Bearer $token');
  });

  test('login without remember keeps the token in memory only', () async {
    final backend = FakeBackend({
      'login': (_) => json({'status': true, 'token': fakeToken(email)}),
      'getDataUser': profile,
    });
    final (auth, session, store) = create(backend, token: 'previous');
    await auth.login(email: email, password: 'irrelevant', remember: false);
    expect(session().isLoggedIn, isTrue);
    expect(store.token, isNull);
  });

  test('a refused login leaves the user logged out', () async {
    final backend = FakeBackend({
      'login': (_) => json({'status': false}, status: 401),
    });
    final (auth, session, store) = create(backend);
    await expectLater(
      auth.login(email: email, password: 'wrong'),
      throwsA(isA<ApiException>()),
    );
    expect(session().isLoggedIn, isFalse);
    expect(store.token, isNull);
    expect(session().expired, isFalse);
  });

  test('restore survives an unreachable server', () async {
    final backend = FakeBackend({'getDataUser': offline});
    final (auth, session, _) = create(backend, token: fakeToken(email));
    await auth.restore();
    expect(session().user?.email, email);
  });

  test('restore does not replace a login that was quicker', () async {
    final backend = FakeBackend({
      'login': (_) => json({'status': true, 'token': fakeToken(email)}),
      'getDataUser': offline,
    });
    final (auth, session, _) = create(backend, token: fakeToken('old@b.c'));
    final login = auth.login(email: email, password: 'irrelevant');
    // The old token is read while the login is under way, or after it.
    await login;
    await auth.restore();
    expect(session().user?.email, email);
  });

  test('expired and damaged tokens end in a clean logged-out state', () async {
    final expired = fakeToken(email, validFor: const Duration(hours: -1));
    for (final token in [expired, 'not-a-token']) {
      final (auth, session, store) = create(FakeBackend(), token: token);
      await auth.restore();
      expect(session().isLoggedIn, isFalse);
      expect(store.token, isNull);
      expect(session().expired, isTrue);
      auth.acknowledgeExpiry();
      expect(session().expired, isFalse);
    }
  });

  test('a token the server rejects logs the user out', () async {
    final backend = FakeBackend({
      'getDataUser': (_) => json({'status': false}, status: 401),
    });
    final (auth, session, store) = create(backend, token: fakeToken(email));
    await auth.restore();
    await pumpEventQueue();
    expect(session().isLoggedIn, isFalse);
    expect(store.token, isNull);
    expect(session().expired, isTrue);
  });

  group('renewing the token', () {
    final old = fakeToken(email, age: const Duration(days: 2));
    final renewed = fakeToken(email, validFor: const Duration(days: 7));
    ResponseBody renew(RequestOptions _) =>
        json({'status': true, 'token': renewed});

    test('happens at the start, once the token is a day old', () async {
      final backend = FakeBackend({
        'getDataUser': profile,
        'renewToken': renew,
      });
      final (auth, session, store) = create(backend, token: old);
      await auth.restore();
      expect(store.token, renewed);
      expect(backend.api.token, renewed);
      expect(session().user?.name, 'An');

      final (fresh, _, _) = create(backend, token: fakeToken(email));
      await fresh.restore();
      expect(backend.calls('renewToken'), 1);
    });

    test('keeps the old token when the answer is of no use', () async {
      for (final answer in <Handler>[
        offline,
        (_) => json({'status': false}, status: 404),
        (_) => json({'status': true}),
        (_) => json({'status': true, 'token': 'damaged'}),
        (_) => json({'status': true, 'token': fakeToken('other@b.c')}),
      ]) {
        final backend = FakeBackend({
          'getDataUser': profile,
          'renewToken': answer,
        });
        final (auth, session, store) = create(backend, token: old);
        await auth.restore();
        expect(store.token, old);
        expect(backend.api.token, old);
        expect(session().isLoggedIn, isTrue);
      }
    });

    test('does not undo a logout that came in between', () async {
      late AuthRepository auth;
      final backend = FakeBackend({
        'getDataUser': profile,
        'logout': (_) => json({'status': true}),
        'renewToken': (request) async {
          await auth.logout();
          return renew(request);
        },
      });
      final (repository, session, store) = create(backend, token: old);
      auth = repository;
      await auth.restore();
      expect(store.token, isNull);
      expect(backend.api.token, isNull);
      expect(session().isLoggedIn, isFalse);
    });

    test('also works later, and stores only what was stored', () async {
      final backend = FakeBackend({
        'login': (_) => json({'status': true, 'token': old}),
        'getDataUser': profile,
        'renewToken': renew,
      });
      for (final remember in [true, false]) {
        final (auth, _, store) = create(backend);
        await auth.renewIfOld();
        await auth.login(email: email, password: 'x', remember: remember);
        await auth.renewIfOld();
        expect(backend.api.token, renewed);
        expect(store.token, remember ? renewed : isNull);
        backend.api.token = null;
      }
      expect(backend.calls('renewToken'), 2);
    });

    test('is not tried after the server refused the token', () async {
      final backend = FakeBackend({
        'getDataUser': (_) => json({'status': false}, status: 401),
        'renewToken': renew,
      });
      final (auth, session, _) = create(backend, token: old);
      await auth.restore();
      expect(backend.calls('renewToken'), 0);
      expect(session().expired, isTrue);
    });
  });

  group('logout', () {
    Future<(AuthRepository, Session Function(), FakeBackend)> loggedIn(
      Handler logout,
    ) async {
      final backend = FakeBackend({'getDataUser': profile, 'logout': logout});
      final (auth, session, _) = create(backend, token: fakeToken(email));
      await auth.restore();
      return (auth, session, backend);
    }

    test('ends the session on the server with its own token', () async {
      final (auth, _, backend) = await loggedIn((_) => json({'status': true}));
      final token = backend.api.token;
      await auth.logout();
      expect(backend.requests.last.path, 'logout');
      expect(backend.requests.last.headers['Authorization'], 'Bearer $token');
      expect(backend.api.token, isNull);
    });

    test('is done here even if the server refuses or is away', () async {
      for (final answer in <Handler>[
        (_) => json({'status': false}, status: 401),
        offline,
      ]) {
        final (auth, session, _) = await loggedIn(answer);
        await auth.logout();
        expect(session(), const Session());
      }
    });
  });
}
