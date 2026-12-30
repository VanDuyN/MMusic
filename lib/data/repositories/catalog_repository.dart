import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/album.dart';
import 'package:mmusic/data/models/artist.dart';
import 'package:mmusic/data/models/catalogue.dart';
import 'package:mmusic/data/models/json_read.dart';
import 'package:mmusic/data/models/music_category.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/data/models/song_page.dart';
import 'package:mmusic/data/search/name_index.dart';
import 'package:mmusic/data/services/api_client.dart';
import 'package:mmusic/data/services/response_cache.dart';

final _log = Logger('catalog');

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(
    ref.watch(apiClientProvider),
    ref.watch(responseCacheProvider),
  ),
);

/// Artists, categories, albums and songs.
///
/// The four full lists are fetched once and kept in memory; concurrent callers
/// share one request. A failed request is not kept, so the next call retries.
/// When the server cannot be reached, the lists saved on the device by the last
/// successful calls are used instead.
class CatalogRepository {
  CatalogRepository(this._api, this._saved);

  final ApiClient _api;
  final ResponseCache _saved;

  Future<List<Artist>>? _artists;
  Future<List<MusicCategory>>? _categories;
  Future<List<Album>>? _albums;
  Future<List<Song>>? _songs;

  /// Of the full list, for searching without the server.
  NameIndex<Song>? _songNames;

  /// The longest text the server searches for.
  static const maxQueryLength = 100;

  bool _mayUseSaved = true;
  bool _usesSaved = false;

  /// Whether a list in memory is the copy saved on the device, which can be
  /// out of date.
  bool get usesSavedCopy => _usesSaved;

  /// Replaces the lists in memory with what the server has now. When that
  /// fails it throws, and the old lists stay.
  Future<void> refresh() async {
    final fresh = CatalogRepository(_api, _saved).._mayUseSaved = false;
    await fresh.all();
    _artists = fresh._artists;
    _categories = fresh._categories;
    _albums = fresh._albums;
    _songs = fresh._songs;
    _usesSaved = false;
  }

  Future<List<Artist>> artists() => _artists ??= _keepUnlessFailed(
    _load('getAllArist', (body) => _parse(body, Artist.fromJson)),
    // The other lists went without the names, so they are asked for again too.
    () => _artists = _albums = _songs = null,
  );

  Future<List<MusicCategory>> categories() => _categories ??= _keepUnlessFailed(
    _load('getAllCategory', (body) => _parse(body, MusicCategory.fromJson)),
    () => _categories = null,
  );

  Future<List<Album>> albums() => _albums ??= _keepUnlessFailed(
    _load('getAllAlbum', _parseAlbums),
    () => _albums = null,
  );

  Future<List<Song>> songs() => _songs ??= _keepUnlessFailed(
    _load('getAllSong', _parseSongs),
    () => _songs = null,
  );

  /// Everything at once, for screens that show or search all of it.
  Future<Catalogue> all() async {
    // Started together; the first failure is the one reported.
    await Future.wait<Object>([artists(), categories(), albums(), songs()]);
    return (
      artists: await artists(),
      categories: await categories(),
      albums: await albums(),
      songs: await songs(),
    );
  }

  /// Not sent again when it fails: the server would count twice if only its
  /// answer got lost.
  Future<void> countPlay(String songId) =>
      _api.post('countPlay', {'id': songId});

  Future<List<Song>> songsByArtist(String artistId) => _ask(
    'getSongByIdArtist',
    {'id': artistId},
    (song) => song.artistIds.contains(artistId),
  );

  Future<List<Song>> songsByCategory(String categoryId) => _ask(
    'getSongByIdCategory',
    {'id': categoryId},
    (song) => song.categoryIds.contains(categoryId),
  );

  /// Songs in the order of [ids]. Ids the server does not know are left out.
  Future<List<Song>> songsByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final wanted = ids.toSet();
    final songs = await _ask('getSongByIds', {
      'ids': ids,
    }, (song) => wanted.contains(song.id));
    final byId = {for (final song in songs) song.id: song};
    return [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
  }

  /// The songs that have every word of [query] in their name or their artist's,
  /// [limit] at a time. [from] is what the page before gave as its next.
  ///
  /// When the server cannot be reached, a search that starts now looks through
  /// the full list instead, if that is in memory or saved. A later page fails,
  /// because the two lists need not fit together.
  Future<SongPage> searchSongs(
    String query, {
    int from = 0,
    int limit = 30,
  }) async {
    var text = query.trim();
    if (text.length > maxQueryLength) {
      text = text.substring(0, maxQueryLength).trimRight();
    }
    if (text.isEmpty) {
      return (songs: const <Song>[], next: null, isSaved: false);
    }
    try {
      final (:body, tag: _) = await _api.get(
        'getAllSong',
        query: {'q': text, 'limit': limit, 'offset': from},
      );
      final songs = await _parseSongs(body!);
      // Counts what the server sent, broken entries included.
      final end = from + (body['success'] as List).length;
      final hasMore = end > from && end < readCount(body['total']);
      return (songs: songs, next: hasMore ? end : null, isSaved: false);
    } on ApiException catch (error) {
      if (from > 0 || !_isUnreachable(error)) rethrow;
      final List<Song> all;
      try {
        all = await songs();
      } on ApiException {
        throw error;
      }
      var names = _songNames;
      if (names == null || names.items != all) {
        _songNames = names = NameIndex(
          all,
          (song) => '${song.name} ${song.artistName}',
        );
      }
      return (songs: names.find(text), next: null, isSaved: true);
    }
  }

  /// Some of the songs. Without the server they are picked from the full list,
  /// if that is in memory or saved.
  Future<List<Song>> _ask(
    String path,
    Map<String, dynamic> body,
    bool Function(Song) matches,
  ) async {
    try {
      final answer = await _api.post(path, body, idempotent: true);
      return await _parseSongs(answer);
    } on ApiException catch (error) {
      if (!_isUnreachable(error)) rethrow;
      final List<Song> all;
      try {
        all = await songs();
      } on ApiException {
        throw error;
      }
      return [...all.where(matches)];
    }
  }

  /// One of the full lists, from the server or else from the device.
  Future<List<T>> _load<T>(
    String path,
    FutureOr<List<T>> Function(Map<String, dynamic>) parse,
  ) async {
    try {
      final tag = await _saved.tagOf(path);
      var answer = await _api.get(path, tag: tag);
      if (answer.body == null) {
        // Nothing new, which saves the download.
        final body = await _saved.read(path);
        if (body != null) return await parse(body);
        answer = await _api.get(path);
      }
      final body = answer.body!;
      final list = await parse(body);
      unawaited(_saved.write(path, body, tag: answer.tag));
      return list;
    } on ApiException catch (error) {
      if (!_mayUseSaved || !_isUnreachable(error)) rethrow;
      final body = await _saved.read(path);
      if (body == null) rethrow;
      final list = await parse(body);
      _log.info('Using the saved $path', error);
      _usesSaved = true;
      return list;
    }
  }

  static bool _isUnreachable(ApiException error) => switch (error.kind) {
    ApiErrorKind.network || ApiErrorKind.timeout || ApiErrorKind.server => true,
    _ => false,
  };

  Future<List<Album>> _parseAlbums(Map<String, dynamic> body) async {
    final names = await _artistNames();
    return [
      for (final album in _parse(body, Album.fromJson))
        album.copyWith(artistName: names[album.artistId] ?? ''),
    ];
  }

  Future<List<Song>> _parseSongs(Map<String, dynamic> body) async {
    final names = await _artistNames();
    return [
      for (final song in _parse(body, Song.fromJson))
        song.copyWith(
          artistName: song.artistIds
              .map((id) => names[id])
              .whereType<String>()
              .where((name) => name.isNotEmpty)
              .join(', '),
        ),
    ];
  }

  /// Artist names are decoration: songs are still useful without them.
  Future<Map<String, String>> _artistNames() async {
    try {
      return {for (final artist in await artists()) artist.id: artist.name};
    } on ApiException {
      return const {};
    }
  }

  static Future<T> _keepUnlessFailed<T>(
    Future<T> request,
    void Function() forget,
  ) async {
    try {
      return await request;
    } catch (_) {
      forget();
      rethrow;
    }
  }

  /// Reads `{status, success: [...]}`. One broken entry is skipped rather than
  /// costing the user the whole list.
  static List<T> _parse<T>(
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final items = body['success'];
    if (items is! List) throw const ApiException(ApiErrorKind.badResponse);
    final result = <T>[];
    for (final item in items) {
      if (item is! Map<String, dynamic>) continue;
      try {
        result.add(fromJson(item));
      } on FormatException catch (error) {
        _log.warning('Skipped a $T from the API', error);
      }
    }
    return List.unmodifiable(result);
  }
}
