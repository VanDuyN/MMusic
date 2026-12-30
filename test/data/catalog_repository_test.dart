import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/album.dart';
import 'package:mmusic/data/models/catalogue.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';

import '../support/fake_backend.dart';
import '../support/memory_response_cache.dart';

ResponseBody list(List<Object?> items) =>
    json({'status': true, 'success': items});

ResponseBody artists(_) => list([
  {'_id': 'a1', 'name': 'An'},
  {'_id': 'a2', 'name': 'Bình'},
]);

Map<String, Object?> song(String id, [List<String> artists = const ['a1']]) => {
  '_id': id,
  'name': 'Song $id',
  'song': 'audio/$id.mp3',
  'idAtrist': artists,
  'idCastegory': ['c1'],
};

final everything = <String, Handler>{
  'getAllArist': artists,
  'getAllCategory': (_) => list([
    {'_id': 'c1', 'name': 'Pop'},
  ]),
  'getAllAlbum': (_) => list([
    {
      '_id': 'b1',
      'name': 'Album',
      'idAtrist': 'a1',
      'song': ['2', '1'],
    },
  ]),
  'getAllSong': (_) => list([
    song('1'),
    song('2', ['a2']),
  ]),
};

void main() {
  test('fills in the names of all artists with one artist request', () async {
    final backend = FakeBackend({
      'getAllArist': artists,
      'getAllSong': (_) => list([
        song('1', ['a1', 'a2']),
        song('2'),
        song('3', ['unknown']),
      ]),
    });
    final songs = await CatalogRepository(
      backend.api,
      MemoryResponseCache(),
    ).songs();
    expect(songs.map((s) => s.artistName), ['An, Bình', 'An', '']);
    expect(backend.calls('getAllArist'), 1);
  });

  test('puts the most played albums first, the others keep their order', () {
    Album album(String id, Object? plays) =>
        Album.fromJson({'_id': id, 'name': id, 'plays': plays});
    final albums = [
      album('a', 0),
      // What an older backend, or an older saved copy, leaves out.
      album('b', null),
      album('c', 7),
      album('d', 'many'),
      album('e', 7),
      album('f', 9),
    ];
    expect(
      [for (final album in albums.mostPlayedFirst) album.id],
      ['f', 'c', 'e', 'a', 'b', 'd'],
    );
  });

  test('shares and keeps a list', () async {
    final backend = FakeBackend({'getAllArist': artists});
    final catalog = CatalogRepository(backend.api, MemoryResponseCache());
    await Future.wait([catalog.artists(), catalog.artists()]);
    await catalog.artists();
    expect(backend.calls('getAllArist'), 1);
  });

  test('retries after a failure instead of keeping it', () async {
    final backend = FakeBackend({'getAllArist': (_) => json({}, status: 500)});
    final catalog = CatalogRepository(backend.api, MemoryResponseCache());
    await expectLater(catalog.artists(), throwsA(isA<ApiException>()));
    backend.handlers['getAllArist'] = artists;
    expect(await catalog.artists(), hasLength(2));
  });

  test('the names come once the artists load after all', () async {
    final backend = FakeBackend({
      ...everything,
      'getAllArist': (_) => json({'status': false}, status: 500),
    });
    final catalog = CatalogRepository(backend.api, MemoryResponseCache());
    await expectLater(catalog.all(), throwsA(isA<ApiException>()));
    backend.handlers['getAllArist'] = artists;
    final all = await catalog.all();
    expect(all.songs.map((s) => s.artistName), ['An', 'Bình']);
    expect(all.albums.single.artistName, 'An');
  });

  test('songs load without artist names when artists fail', () async {
    final backend = FakeBackend({
      'getAllArist': (_) => json({}, status: 500),
      'getAllSong': (_) => list([song('1')]),
    });
    final songs = await CatalogRepository(
      backend.api,
      MemoryResponseCache(),
    ).songs();
    expect(songs.single.artistName, '');
  });

  test('skips broken entries and tolerates missing fields', () async {
    final backend = FakeBackend({
      'getAllArist': (_) => list([
        {'name': 'no id'},
        'nonsense',
        {'_id': 'a1'},
      ]),
    });
    final result = await CatalogRepository(
      backend.api,
      MemoryResponseCache(),
    ).artists();
    expect(result.single.id, 'a1');
    expect(result.single.name, '');
  });

  test(
    'songsByIds keeps the requested order and skips the empty call',
    () async {
      final backend = FakeBackend({
        'getAllArist': artists,
        'getSongByIds': (_) => list([song('1'), song('2')]),
      });
      final catalog = CatalogRepository(backend.api, MemoryResponseCache());
      final songs = await catalog.songsByIds(['2', 'gone', '1']);
      expect(songs.map((s) => s.id), ['2', '1']);
      expect(await catalog.songsByIds([]), isEmpty);
      expect(backend.calls('getSongByIds'), 1);
    },
  );

  group('refresh', () {
    test('replaces the lists', () async {
      final backend = FakeBackend(everything);
      final catalog = CatalogRepository(backend.api, MemoryResponseCache());
      expect(await catalog.songs(), hasLength(2));
      backend.handlers['getAllSong'] = (_) => list([song('9')]);
      await catalog.refresh();
      expect((await catalog.songs()).single.id, '9');
    });

    test('keeps the old lists and throws when it fails', () async {
      final backend = FakeBackend(everything);
      final catalog = CatalogRepository(backend.api, MemoryResponseCache());
      final before = await catalog.all();
      backend.handlers['getAllSong'] = offline;
      await expectLater(catalog.refresh(), throwsA(isA<ApiException>()));
      expect((await catalog.all()).songs, same(before.songs));
      expect(catalog.usesSavedCopy, isFalse);
    });
  });

  group('a list that has not changed', () {
    late MemoryResponseCache saved;
    late FakeBackend backend;

    ResponseBody tagged(RequestOptions request) {
      if (request.headers['if-none-match'] == 'W/"1"') {
        return text('', status: 304);
      }
      final answer = everything[request.uri.path.substring(1)]!(request);
      return (answer as ResponseBody)..headers['etag'] = ['W/"1"'];
    }

    setUp(() async {
      saved = MemoryResponseCache();
      backend = FakeBackend({for (final path in everything.keys) path: tagged});
      await CatalogRepository(backend.api, saved).all();
      backend.requests.clear();
    });

    test('is not downloaded again', () async {
      final catalog = CatalogRepository(backend.api, saved);
      final all = await catalog.all();
      expect(all.songs.map((s) => s.artistName), ['An', 'Bình']);
      expect(catalog.usesSavedCopy, isFalse);
      expect(backend.requests, hasLength(4));
    });

    test('is downloaded when the saved one is gone', () async {
      saved.bodies.clear();
      final all = await CatalogRepository(backend.api, saved).all();
      expect(all.songs, hasLength(2));
      expect(backend.requests, hasLength(8));
      expect(saved.bodies, hasLength(4));
    });
  });

  group('without the server', () {
    late FakeBackend backend;
    late CatalogRepository catalog;

    // The app was used once, and is started again.
    setUp(() async {
      final saved = MemoryResponseCache();
      backend = FakeBackend(everything);
      await CatalogRepository(backend.api, saved).all();
      backend.handlers
        ..['getSongByIdArtist'] = offline
        ..['getSongByIdCategory'] = offline
        ..['getSongByIds'] = offline
        ..updateAll((_, _) => offline);
      catalog = CatalogRepository(backend.api, saved);
    });

    test('shows the saved lists', () async {
      final all = await catalog.all();
      expect(all.songs.map((s) => s.artistName), ['An', 'Bình']);
      expect(all.albums.single.songIds, ['2', '1']);
      expect(all.categories.single.id, 'c1');
      expect(catalog.usesSavedCopy, isTrue);
    });

    test('picks the songs asked for from the saved ones', () async {
      Future<List<String>> ids(Future<List<Song>> songs) async => [
        for (final song in await songs) song.id,
      ];
      expect(await ids(catalog.songsByArtist('a2')), ['2']);
      expect(await ids(catalog.songsByCategory('c1')), ['1', '2']);
      expect(await ids(catalog.songsByIds(['2', 'gone', '1'])), ['2', '1']);
    });

    test('uses the server again after a refresh', () async {
      await catalog.all();
      await expectLater(catalog.refresh(), throwsA(isA<ApiException>()));
      expect(catalog.usesSavedCopy, isTrue);
      backend.handlers.addAll(everything);
      await catalog.refresh();
      expect(catalog.usesSavedCopy, isFalse);
    });

    test('reports the failure when nothing was saved', () async {
      final empty = CatalogRepository(backend.api, MemoryResponseCache());
      final failure = throwsA(
        isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.network),
      );
      await expectLater(empty.all(), failure);
      await expectLater(empty.songsByArtist('a1'), failure);
    });
  });

  test('a refusal is not hidden behind the saved lists', () async {
    final saved = MemoryResponseCache();
    final backend = FakeBackend(everything);
    await CatalogRepository(backend.api, saved).all();
    backend.handlers.updateAll(
      (_, _) =>
          (_) => json({}, status: 404),
    );
    final catalog = CatalogRepository(backend.api, saved);
    await expectLater(catalog.songs(), throwsA(isA<ApiException>()));
    await expectLater(
      catalog.songsByArtist('a1'),
      throwsA(isA<ApiException>()),
    );
  });

  test('does not save an answer it cannot use', () async {
    final saved = MemoryResponseCache();
    final backend = FakeBackend({
      'getAllArist': (_) => json({'status': true}),
    });
    final catalog = CatalogRepository(backend.api, saved);
    await expectLater(catalog.artists(), throwsA(isA<ApiException>()));
    expect(saved.bodies, isEmpty);
  });

  group('search', () {
    test('counts broken entries, so that no song is skipped', () async {
      final backend = FakeBackend({
        'getAllArist': artists,
        'getAllSong': (_) => json({
          'status': true,
          'success': [
            song('1'),
            {'name': 'No id'},
          ],
          'total': 3,
        }),
      });
      final page = await CatalogRepository(
        backend.api,
        MemoryResponseCache(),
      ).searchSongs('song', limit: 2);
      expect(page.songs.single.id, '1');
      expect(page.next, 2);
    });

    test('an empty page ends it, whatever the total says', () async {
      final backend = FakeBackend({
        'getAllSong': (_) =>
            json({'status': true, 'success': <Object>[], 'total': 9}),
      });
      final page = await CatalogRepository(
        backend.api,
        MemoryResponseCache(),
      ).searchSongs('song', from: 5);
      expect(page.next, isNull);
    });

    test('sends no more text than the server takes', () async {
      final asked = <String?>[];
      final backend = FakeBackend({
        'getAllSong': (request) {
          asked.add(request.uri.queryParameters['q']);
          return list([]);
        },
      });
      await CatalogRepository(
        backend.api,
        MemoryResponseCache(),
      ).searchSongs('a' * 300);
      expect(asked.single, hasLength(CatalogRepository.maxQueryLength));
    });

    test('reports the failure when nothing is saved either', () async {
      final backend = FakeBackend({'getAllSong': offline});
      await expectLater(
        CatalogRepository(
          backend.api,
          MemoryResponseCache(),
        ).searchSongs('song'),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
