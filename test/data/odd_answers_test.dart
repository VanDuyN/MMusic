import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/data/repositories/playlists_repository.dart';
import 'package:mmusic/data/services/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_backend.dart';
import '../support/memory_session_store.dart';
import '../support/test_container.dart';

/// Values a server could send where the app expects something else.
const _values = <Object?>[
  null,
  true,
  -1,
  1.5,
  '',
  'text',
  <Object>[],
  <String, Object>{},
  [null, 1, 'x', <Object>[], <String, Object>{}],
  [
    {'_id': null},
    {'_id': 7, 'name': 1, 'song': <Object>[], 'songs': 3, 'plays': 'many'},
    {
      '_id': 'x',
      'name': <Object>[],
      'image': 1,
      'idAtrist': <String, Object>{},
      'idCastegory': [null, <Object>[]],
      'lirics': 0,
      'songs': [
        null,
        1,
        {'a': 1},
      ],
    },
  ],
  {'_id': 5, 'name': null, 'songs': 'x', 'email': <Object>[], 'image': 2},
];

/// A bad answer may only show as an [ApiException]: the screens handle nothing
/// else.
void main() {
  for (final value in _values) {
    for (final status in [200, 400, 500]) {
      test('status $status with $value', () async {
        final bodies = [
          value,
          {'status': value, 'success': value, 'data': value, 'token': value},
        ];
        SharedPreferences.setMockInitialValues({});
        final preferences = await SharedPreferences.getInstance();
        for (final body in bodies) {
          final backend = FakeBackend();
          for (final path in _paths) {
            backend.handlers[path] = (_) => json(body, status: status);
          }
          final container = testContainer(
            backend: backend,
            store: MemorySessionStore(fakeToken('a@b.c')),
            overrides: [
              sharedPreferencesProvider.overrideWithValue(preferences),
            ],
          );
          final auth = container.read(authRepositoryProvider.notifier);
          final catalog = container.read(catalogRepositoryProvider);
          await auth.restore();
          final favourites = container.read(
            favouritesRepositoryProvider.notifier,
          );
          final playlists = container.read(
            playlistsRepositoryProvider.notifier,
          );

          final history = container.read(historyRepositoryProvider.notifier);

          final calls = <String, Future<Object?> Function()>{
            'all': catalog.all,
            'refresh': catalog.refresh,
            'songsByArtist': () => catalog.songsByArtist('a'),
            'songsByCategory': () => catalog.songsByCategory('c'),
            'songsByIds': () => catalog.songsByIds(['s']),
            'countPlay': () => catalog.countPlay('s'),
            'favourites': favourites.load,
            'toggle': () => favourites.toggle('s'),
            'syncHistory': history.sync,
            'playlists': () =>
                container.read(playlistsRepositoryProvider.future),
            'create': () => playlists.create('n'),
            'rename playlist': () => playlists.rename('x', 'n'),
            'addSong': () => playlists.addSong('x', 's'),
            'removeSong': () => playlists.removeSong('x', 's'),
            'moveSong': () => playlists.moveSong('x', 's'),
            'delete': () => playlists.delete('x'),
            'refreshProfile': auth.refreshProfile,
            'rename': () => auth.rename('n'),
            'changePassword': () =>
                auth.changePassword(current: 'a', next: 'b'),
            'register': () =>
                auth.register(name: 'n', email: 'a@b.c', password: 'p'),
            'deleteAccount': () => auth.deleteAccount(password: 'p'),
            'login': () => auth.login(email: 'a@b.c', password: 'p'),
            'logout': auth.logout,
          };
          for (final MapEntry(key: name, value: call) in calls.entries) {
            try {
              await call();
            } on ApiException {
              // What the screens expect.
            } on Object catch (error, stack) {
              fail('$name threw $error for $body\n$stack');
            }
          }
          container.dispose();
        }
      });
    }
  }
}

const _paths = [
  'getAllArist',
  'getAllCategory',
  'getAllAlbum',
  'getAllSong',
  'getSongByIdArtist',
  'getSongByIdCategory',
  'getSongByIds',
  'countPlay',
  'register',
  'login',
  'renewToken',
  'logout',
  'getDataUser',
  'updateName',
  'changePassword',
  'deleteAccount',
  'getAllFavourite',
  'addFavourite',
  'deleteFavourite',
  'syncHistory',
  'getAllPlaylist',
  'createPlaylist',
  'renamePlaylist',
  'addSongToPlaylist',
  'removeSongFromPlaylist',
  'moveSongInPlaylist',
  'deletePlaylist',
];
