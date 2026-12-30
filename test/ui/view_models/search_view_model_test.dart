import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/features/search/view_model/search_state.dart';
import 'package:mmusic/ui/features/search/view_model/search_view_model.dart';

import '../../support/fake_backend.dart';
import '../../support/sample_catalogue.dart';
import '../../support/test_container.dart';

Map<String, dynamic> song(int number) => {
  '_id': 'n$number',
  'name': 'Number $number',
  'idAtrist': ['a1'],
  'idCastegory': ['c1'],
  'song': 'audio/$number.mp3',
  'image': '',
  'lirics': '',
};

void main() {
  late FutureOr<ResponseBody> Function(RequestOptions) answer;
  late List<Map<String, String>> asked;
  late ProviderContainer container;
  late ProviderSubscription<SearchState?> found;
  late SearchViewModel search;

  final seventy = [for (var i = 0; i < 70; i++) song(i)];

  setUp(() async {
    asked = [];
    final handlers = catalogueHandlers();
    final all = handlers['getAllSong']!;
    answer = all;
    container = testContainer(
      backend: FakeBackend({
        ...handlers,
        'getAllSong': (request) {
          final query = request.uri.queryParameters;
          if (query.isEmpty) return all(request);
          asked.add(query);
          return answer(request);
        },
      }),
    );
    await container.read(catalogueViewModelProvider.future);
    found = container.listen(searchViewModelProvider, (_, _) {});
    search = container.read(searchViewModelProvider.notifier);
  });

  /// Waits until nothing is being loaded.
  Future<SearchState> done() async {
    while (found.read()!.isLoading) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    return found.read()!;
  }

  List<String> songIds() => [for (final it in found.read()!.songs) it.id];

  test('names on the device match at once, songs after the server', () async {
    search.search('hoang');
    expect(found.read()!.artists.single.id, 'a1');
    expect(found.read()!.albums.single.id, 'b1');
    expect(found.read()!.isLoading, isTrue);
    expect(songIds(), isEmpty);

    await done();
    expect(songIds(), ['s1', 's3']);
    expect(asked.single, {'q': 'hoang', 'limit': '30', 'offset': '0'});
  });

  test('typing on asks once, for what was typed last', () async {
    for (final text in ['d', 'de', 'dem', 'dem ']) {
      search.search(text);
    }
    await done();
    expect(asked.map((query) => query['q']), ['dem']);
    expect(songIds(), ['s2']);
  });

  test('has nothing once the text is gone, also not later', () async {
    search
      ..search('dem')
      ..search('  ');
    expect(found.read(), isNull);
    await Future<void>.delayed(SearchViewModel.typingPause * 2);
    expect(found.read(), isNull);
    expect(asked, isEmpty);
  });

  test('a late answer to an earlier search is dropped', () async {
    final first = Completer<void>();
    final normal = answer;
    answer = (request) async {
      if (request.uri.queryParameters['q'] == 'dem') await first.future;
      return normal(request);
    };
    search.search('dem');
    await Future<void>.delayed(SearchViewModel.typingPause * 1.5);
    search.search('mua');
    await done();
    first.complete();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(songIds(), ['s3']);
  });

  test('loads page after page, without repeats, until the last', () async {
    answer = (request) => songsPage(request, seventy);
    search.search('number');
    await done();
    expect(songIds(), hasLength(30));

    // A new song at the front has moved the rest by one.
    answer = (request) => songsPage(request, [song(99), ...seventy]);
    await Future.wait([search.loadMore(), search.loadMore()]);
    expect(songIds(), hasLength(59));
    await search.loadMore();
    expect(found.read()!.next, isNull);
    expect(songIds().toSet(), hasLength(70));
    await search.loadMore();
    expect(asked.map((query) => query['offset']), ['0', '30', '60']);
  });

  test('a page that fails keeps the songs and can be asked again', () async {
    answer = (request) => songsPage(request, seventy);
    search.search('number');
    await done();

    answer = offline;
    await search.loadMore();
    expect(found.read()!.error, isA<ApiException>());
    expect(songIds(), hasLength(30));
    final requests = asked.length;
    await search.loadMore();
    expect(asked, hasLength(requests), reason: 'waits for the retry');

    answer = (request) => songsPage(request, seventy);
    await search.retry();
    expect(found.read()!.error, isNull);
    expect(songIds(), hasLength(60));
  });

  test('without the server it searches the device, and says so', () async {
    answer = offline;
    search.search('hoang dung');
    await done();
    expect(found.read()!.isSaved, isTrue);
    expect(songIds(), ['s1', 's3']);

    answer = catalogueHandlers()['getAllSong']!;
    await search.retry();
    expect(found.read()!.isSaved, isFalse);
    expect(songIds(), ['s1', 's3']);
  });

  test('a refusal is an error, not a search on the device', () async {
    answer = (_) => json({'status': false, 'success': 'No'}, status: 400);
    search.search('dem');
    expect((await done()).error, isA<ApiException>());
    expect(songIds(), isEmpty);
  });
}
