import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/favourites.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';

import '../support/fake_backend.dart';
import '../support/memory_session_store.dart';
import '../support/test_container.dart';

void main() {
  late FakeBackend backend;
  late AuthRepository auth;
  late FavouritesRepository repository;
  late Favourites Function() favourites;

  setUp(() {
    backend = FakeBackend({
      'getDataUser': (_) => json({
        'status': true,
        'data': {'email': 'a@b.c'},
      }),
      'getAllFavourite': (_) => json({
        'status': true,
        'success': ['2', '1'],
      }),
      'addFavourite': (_) => json({'status': true}),
      'deleteFavourite': (_) => json({'status': true}),
    });
    final container = testContainer(
      backend: backend,
      store: MemorySessionStore(fakeToken('a@b.c')),
    );
    auth = container.read(authRepositoryProvider.notifier);
    repository = container.read(favouritesRepositoryProvider.notifier);
    favourites = container.listen(favouritesRepositoryProvider, (_, _) {}).read;
  });

  Future<void> logIn() async {
    await auth.restore();
    do {
      await pumpEventQueue();
    } while (favourites().isLoading);
  }

  test('loads after login and empties after logout', () async {
    expect(favourites().ids, isEmpty);
    expect(backend.requests, isEmpty);
    await logIn();
    expect(favourites().ids, ['2', '1']);
    await auth.logout();
    expect(favourites().ids, isEmpty);
  });

  test('toggle shows at once and tells the server which way', () async {
    await logIn();
    final adding = repository.toggle('3');
    expect(favourites().ids, ['3', '2', '1']);
    await adding;
    await repository.toggle('2');
    expect(favourites().ids, ['3', '1']);
    expect(backend.calls('addFavourite'), 1);
    expect(backend.calls('deleteFavourite'), 1);
  });

  test('takes the change back when the server refuses', () async {
    await logIn();
    backend.handlers['addFavourite'] = (_) => json({}, status: 500);
    await expectLater(repository.toggle('3'), throwsA(isA<ApiException>()));
    expect(favourites().contains('3'), isFalse);
  });

  test('ignores a second tap while the first is on its way', () async {
    await logIn();
    final answer = Completer<ResponseBody>();
    backend.handlers['addFavourite'] = (_) => answer.future;
    final first = repository.toggle('3');
    await repository.toggle('3');
    answer.complete(json({'status': true}));
    await first;
    expect(favourites().contains('3'), isTrue);
    expect(backend.calls('deleteFavourite'), 0);
  });

  test('keeps the reason when loading fails', () async {
    backend.handlers['getAllFavourite'] = (_) => json({}, status: 500);
    await logIn();
    expect(favourites().error, isA<ApiException>());
    expect(favourites().isLoading, isFalse);
  });

  test('a list on its way does not undo a change', () async {
    await logIn();
    final answer = Completer<ResponseBody>();
    backend.handlers['getAllFavourite'] = (_) => answer.future;
    final loading = repository.load();
    await repository.toggle('3');
    await repository.toggle('2');
    answer.complete(
      json({
        'status': true,
        'success': ['2', '1'],
      }),
    );
    await loading;
    expect(favourites().ids, ['3', '1']);
    // The next list is the truth again.
    backend.handlers['getAllFavourite'] = (_) => json({
      'status': true,
      'success': ['1'],
    });
    await repository.load();
    expect(favourites().ids, ['1']);
  });

  test('a refused change does not come back with the list', () async {
    await logIn();
    final answer = Completer<ResponseBody>();
    backend.handlers['getAllFavourite'] = (_) => answer.future;
    backend.handlers['addFavourite'] = (_) => json({}, status: 500);
    final loading = repository.load();
    await expectLater(repository.toggle('3'), throwsA(isA<ApiException>()));
    answer.complete(
      json({
        'status': true,
        'success': ['1'],
      }),
    );
    await loading;
    expect(favourites().ids, ['1']);
  });

  test('a change after a failed load brings the whole list', () async {
    final list = backend.handlers['getAllFavourite']!;
    backend.handlers['getAllFavourite'] = (_) => json({}, status: 500);
    await logIn();
    expect(favourites().isLoaded, isFalse);
    backend.handlers['getAllFavourite'] = list;
    await repository.toggle('3');
    await pumpEventQueue();
    expect(favourites().ids, ['3', '2', '1']);
    expect(favourites().isLoaded, isTrue);
  });
}
