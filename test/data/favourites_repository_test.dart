import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:mmusic/data/services/api_exception.dart';
import 'package:mmusic/data/services/session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_backend.dart';

void main() {
  late FakeBackend backend;
  late AuthRepository auth;
  late FavouritesRepository favourites;

  setUp(() async {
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
    SharedPreferences.setMockInitialValues({'token': fakeToken('a@b.c')});
    auth = AuthRepository(
      backend.api,
      SessionStore(await SharedPreferences.getInstance()),
    );
    favourites = FavouritesRepository(backend.api, auth);
  });

  Future<void> logIn() async {
    await auth.restore();
    await pumpEventQueue();
  }

  test('loads after login and empties after logout', () async {
    expect(favourites.ids, isEmpty);
    expect(backend.requests, isEmpty);
    await logIn();
    expect(favourites.ids, ['2', '1']);
    await auth.logout();
    expect(favourites.ids, isEmpty);
  });

  test('toggle shows at once and tells the server which way', () async {
    await logIn();
    final adding = favourites.toggle('3');
    expect(favourites.ids, ['3', '2', '1']);
    await adding;
    await favourites.toggle('2');
    expect(favourites.ids, ['3', '1']);
    expect(backend.calls('addFavourite'), 1);
    expect(backend.calls('deleteFavourite'), 1);
  });

  test('takes the change back when the server refuses', () async {
    await logIn();
    backend.handlers['addFavourite'] = (_) => json({}, status: 500);
    await expectLater(favourites.toggle('3'), throwsA(isA<ApiException>()));
    expect(favourites.contains('3'), isFalse);
  });

  test('ignores a second tap while the first is on its way', () async {
    await logIn();
    final answer = Completer<http.Response>();
    backend.handlers['addFavourite'] = (_) => answer.future;
    final first = favourites.toggle('3');
    await favourites.toggle('3');
    answer.complete(json({'status': true}));
    await first;
    expect(favourites.contains('3'), isTrue);
    expect(backend.calls('deleteFavourite'), 0);
  });

  test('keeps the reason when loading fails', () async {
    backend.handlers['getAllFavourite'] = (_) => json({}, status: 500);
    await logIn();
    expect(favourites.error, isA<ApiException>());
    expect(favourites.isLoading, isFalse);
  });
}
