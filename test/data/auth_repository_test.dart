import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/services/api_exception.dart';

import '../support/fake_backend.dart';
import '../support/memory_session_store.dart';

const email = 'an@example.com';

(AuthRepository, MemorySessionStore) create(
  FakeBackend backend, {
  String? token,
}) {
  final store = MemorySessionStore(token);
  return (AuthRepository(backend.api, store), store);
}

http.Response profile(http.Request request) => json({
  'status': true,
  'data': {'email': email, 'name': 'An', 'image': ''},
});

void main() {
  test('starts logged out without a stored token', () async {
    final (auth, _) = create(FakeBackend());
    await auth.restore();
    expect(auth.isLoggedIn, isFalse);
    expect(auth.takeSessionExpired(), isFalse);
  });

  test('login stores the token, authorises requests, loads the name', () async {
    final token = fakeToken(email);
    final backend = FakeBackend({
      'login': (_) => json({'status': true, 'token': token}),
      'getDataUser': profile,
    });
    final (auth, store) = create(backend);
    await auth.login(email: ' $email ', password: 'irrelevant');

    expect(auth.user?.name, 'An');
    expect(store.token, token);
    expect(bodyOf(backend.requests.first)['email'], email);
    expect(backend.requests.last.headers['Authorization'], 'Bearer $token');
  });

  test('login without remember keeps the token in memory only', () async {
    final backend = FakeBackend({
      'login': (_) => json({'status': true, 'token': fakeToken(email)}),
      'getDataUser': profile,
    });
    final (auth, store) = create(backend, token: 'previous');
    await auth.login(email: email, password: 'irrelevant', remember: false);
    expect(auth.isLoggedIn, isTrue);
    expect(store.token, isNull);
  });

  test('a refused login leaves the user logged out', () async {
    final backend = FakeBackend({
      'login': (_) => json({'status': false}, status: 401),
    });
    final (auth, store) = create(backend);
    await expectLater(
      auth.login(email: email, password: 'wrong'),
      throwsA(isA<ApiException>()),
    );
    expect(auth.isLoggedIn, isFalse);
    expect(store.token, isNull);
    expect(auth.takeSessionExpired(), isFalse);
  });

  test('restore survives an unreachable server', () async {
    final backend = FakeBackend({
      'getDataUser': (_) => throw http.ClientException('offline'),
    });
    final (auth, _) = create(backend, token: fakeToken(email));
    await auth.restore();
    expect(auth.user?.email, email);
  });

  test('expired and damaged tokens end in a clean logged-out state', () async {
    final expired = fakeToken(email, validFor: const Duration(hours: -1));
    for (final token in [expired, 'not-a-token']) {
      final (auth, store) = create(FakeBackend(), token: token);
      await auth.restore();
      expect(auth.isLoggedIn, isFalse);
      expect(store.token, isNull);
      expect(auth.takeSessionExpired(), isTrue);
      expect(auth.takeSessionExpired(), isFalse);
    }
  });

  test('a token the server rejects logs the user out', () async {
    final backend = FakeBackend({
      'getDataUser': (_) => json({'status': false}, status: 401),
    });
    final (auth, store) = create(backend, token: fakeToken(email));
    await auth.restore();
    await pumpEventQueue();
    expect(auth.isLoggedIn, isFalse);
    expect(store.token, isNull);
    expect(auth.takeSessionExpired(), isTrue);
  });
}
