import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/features/search/view_model/search_view_model.dart';
import 'package:mmusic/ui/features/songs/view_model/favourite_songs_view_model.dart';
import 'package:mmusic/ui/features/songs/view_model/song_list_view_model.dart';

import '../../support/fake_backend.dart';
import '../../support/memory_session_store.dart';
import '../../support/sample_catalogue.dart';
import '../../support/test_container.dart';

void main() {
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() {
    backend = FakeBackend({
      ...catalogueHandlers(),
      'getDataUser': offline,
      'getAllFavourite': (_) => json({
        'status': true,
        'success': ['s3', 'gone', 's1'],
      }),
      'deleteFavourite': (_) => json({'status': true}),
    });
    container = testContainer(
      backend: backend,
      store: MemorySessionStore(fakeToken('a@b.c')),
    );
  });

  group('song list', () {
    test('a refresh may outlive its screen', () async {
      final provider = songListViewModelProvider((
        kind: SongListKind.artist,
        id: 'a2',
      ));
      final screen = container.listen(provider, (_, _) {});
      await container.read(provider.future);
      final refreshing = container.read(provider.notifier).refresh();
      screen.close();
      await expectLater(refreshing, completes);
    });

    Future<List<String>> idsOf(SongListKind kind, String id) async {
      final provider = songListViewModelProvider((kind: kind, id: id));
      container.listen(provider, (_, _) {});
      return [
        for (final song in await container.read(provider.future)) song.id,
      ];
    }

    test('has the songs of an album, an artist and a category', () async {
      expect(await idsOf(SongListKind.album, 'b1'), ['s1', 's3']);
      expect(await idsOf(SongListKind.artist, 'a2'), ['s2']);
      expect(await idsOf(SongListKind.category, 'c1'), ['s1', 's2', 's3']);
    });

    test('says when the album is gone', () async {
      await expectLater(
        idsOf(SongListKind.album, 'gone'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.notFound,
          ),
        ),
      );
    });

    test('keeps its songs when asking again fails', () async {
      final provider = songListViewModelProvider((
        kind: SongListKind.artist,
        id: 'a2',
      ));
      await idsOf(SongListKind.artist, 'a2');
      backend.handlers.updateAll((_, _) => offline);
      await expectLater(
        container.read(provider.notifier).refresh(),
        throwsA(isA<ApiException>()),
      );
      expect(container.read(provider).value, hasLength(1));
    });

    test('an album has its new songs after asking again', () async {
      final provider = songListViewModelProvider((
        kind: SongListKind.album,
        id: 'b1',
      ));
      expect(await idsOf(SongListKind.album, 'b1'), ['s1', 's3']);
      backend.handlers['getAllAlbum'] = (_) => json({
        'status': true,
        'success': [
          {
            '_id': 'b1',
            'song': ['s2'],
          },
        ],
      });
      await container.read(provider.notifier).refresh();
      expect(container.read(provider).value?.single.id, 's2');
    });
  });

  test('favourites follow the login and each change', () async {
    final favourites = container.listen(favouriteSongsProvider, (_, _) {});
    List<String>? ids() => favourites.read()?.value?.map((s) => s.id).toList();
    expect(favourites.read(), isNull);

    await container.read(authRepositoryProvider.notifier).restore();
    await container.read(catalogueViewModelProvider.future);
    while (container.read(favouritesRepositoryProvider).isLoading) {
      await pumpEventQueue();
    }
    await container.read(catalogueViewModelProvider.future);
    expect(ids(), ['s3', 's1']);

    await container.read(favouritesRepositoryProvider.notifier).toggle('s3');
    expect(ids(), ['s1']);
    await container.read(authRepositoryProvider.notifier).logout();
    expect(favourites.read(), isNull);
  });

  test('search has no result until there is something to look for', () async {
    final found = container.listen(searchViewModelProvider, (_, _) {});
    final search = container.read(searchViewModelProvider.notifier);
    search.search('dem');
    expect(found.read(), isNull, reason: 'the catalogue is still loading');

    await container.read(catalogueViewModelProvider.future);
    expect(found.read()?.songs.single.id, 's2');
    search.search('  ');
    expect(found.read(), isNull);
  });
}
