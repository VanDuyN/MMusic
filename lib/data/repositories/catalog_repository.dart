import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/album.dart';
import 'package:mmusic/data/models/artist.dart';
import 'package:mmusic/data/models/catalogue.dart';
import 'package:mmusic/data/models/music_category.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/data/services/api_client.dart';

final _log = Logger('catalog');

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(ref.watch(apiClientProvider)),
);

/// Artists, categories, albums and songs.
///
/// The four full lists are fetched once and kept in memory; concurrent callers
/// share one request. A failed request is not kept, so the next call retries.
class CatalogRepository {
  CatalogRepository(this._api);

  final ApiClient _api;

  Future<List<Artist>>? _artists;
  Future<List<MusicCategory>>? _categories;
  Future<List<Album>>? _albums;
  Future<List<Song>>? _songs;

  /// Drops the kept lists, so that the next calls go to the server.
  void invalidate() {
    _artists = null;
    _categories = null;
    _albums = null;
    _songs = null;
  }

  Future<List<Artist>> artists() => _artists ??= _keepUnlessFailed(
    _api.get('getAllArist').then((body) => _parse(body, Artist.fromJson)),
    () => _artists = null,
  );

  Future<List<MusicCategory>> categories() => _categories ??= _keepUnlessFailed(
    _api
        .get('getAllCategory')
        .then((body) => _parse(body, MusicCategory.fromJson)),
    () => _categories = null,
  );

  Future<List<Album>> albums() =>
      _albums ??= _keepUnlessFailed(_loadAlbums(), () => _albums = null);

  Future<List<Song>> songs() => _songs ??= _keepUnlessFailed(
    _api.get('getAllSong').then(_parseSongs),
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

  Future<List<Song>> songsByArtist(String artistId) => _api
      .post('getSongByIdArtist', {'id': artistId}, idempotent: true)
      .then(_parseSongs);

  Future<List<Song>> songsByCategory(String categoryId) => _api
      .post('getSongByIdCategory', {'id': categoryId}, idempotent: true)
      .then(_parseSongs);

  /// Songs in the order of [ids]. Ids the server does not know are left out.
  Future<List<Song>> songsByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final songs = await _api
        .post('getSongByIds', {'ids': ids}, idempotent: true)
        .then(_parseSongs);
    final byId = {for (final song in songs) song.id: song};
    return [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
  }

  Future<List<Album>> _loadAlbums() async {
    final body = await _api.get('getAllAlbum');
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
