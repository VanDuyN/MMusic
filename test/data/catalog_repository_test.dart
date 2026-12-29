import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/data/services/api_exception.dart';

import '../support/fake_backend.dart';

http.Response list(List<Object?> items) =>
    json({'status': true, 'success': items});

final artists = list([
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

void main() {
  test('fills in the names of all artists with one artist request', () async {
    final backend = FakeBackend({
      'getAllArist': (_) => artists,
      'getAllSong': (_) => list([
        song('1', ['a1', 'a2']),
        song('2'),
        song('3', ['unknown']),
      ]),
    });
    final songs = await CatalogRepository(backend.api).songs();
    expect(songs.map((s) => s.artistName), ['An, Bình', 'An', '']);
    expect(backend.calls('getAllArist'), 1);
  });

  test('shares and keeps a list until it is invalidated', () async {
    final backend = FakeBackend({'getAllArist': (_) => artists});
    final catalog = CatalogRepository(backend.api);
    await Future.wait([catalog.artists(), catalog.artists()]);
    await catalog.artists();
    expect(backend.calls('getAllArist'), 1);
    catalog.invalidate();
    await catalog.artists();
    expect(backend.calls('getAllArist'), 2);
  });

  test('retries after a failure instead of keeping it', () async {
    final backend = FakeBackend({'getAllArist': (_) => json({}, status: 500)});
    final catalog = CatalogRepository(backend.api);
    await expectLater(catalog.artists(), throwsA(isA<ApiException>()));
    backend.handlers['getAllArist'] = (_) => artists;
    expect(await catalog.artists(), hasLength(2));
  });

  test('songs load without artist names when artists fail', () async {
    final backend = FakeBackend({
      'getAllArist': (_) => json({}, status: 500),
      'getAllSong': (_) => list([song('1')]),
    });
    final songs = await CatalogRepository(backend.api).songs();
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
    final result = await CatalogRepository(backend.api).artists();
    expect(result.single.id, 'a1');
    expect(result.single.name, '');
  });

  test(
    'songsByIds keeps the requested order and skips the empty call',
    () async {
      final backend = FakeBackend({
        'getAllArist': (_) => artists,
        'getSongByIds': (_) => list([song('1'), song('2')]),
      });
      final catalog = CatalogRepository(backend.api);
      final songs = await catalog.songsByIds(['2', 'gone', '1']);
      expect(songs.map((s) => s.id), ['2', '1']);
      expect(await catalog.songsByIds([]), isEmpty);
      expect(backend.calls('getSongByIds'), 1);
    },
  );
}
