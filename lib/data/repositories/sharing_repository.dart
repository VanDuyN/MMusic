import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/config/app_config.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/json_read.dart';
import 'package:mmusic/data/models/shared_playlist.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/data/services/api_client.dart';
import 'package:mmusic/data/services/share_sheet.dart';

final sharingRepositoryProvider = Provider<SharingRepository>(
  (ref) => SharingRepository(
    ref.watch(apiClientProvider),
    ref.watch(catalogRepositoryProvider),
    ref.watch(shareSheetProvider),
  ),
);

/// Links to songs and playlists: sending them, and what is behind them.
///
/// A link is a page of the backend, because chat apps only make web addresses
/// clickable. That page opens the app.
class SharingRepository {
  SharingRepository(this._api, this._catalog, this._sheet);

  final ApiClient _api;
  final CatalogRepository _catalog;
  final ShareSheet _sheet;

  /// False when the link was copied, because the system could not send it.
  Future<bool> sendSong(Song song, {Rect? origin}) =>
      _send(song.name, 'songs/${Uri.encodeComponent(song.id)}', origin);

  /// [code] is the one its owner got by sharing it.
  Future<bool> sendPlaylist(String name, String code, {Rect? origin}) =>
      _send(name, 'playlists/${Uri.encodeComponent(code)}', origin);

  Future<bool> _send(String name, String page, Rect? origin) =>
      _sheet.send('$name\n${AppConfig.apiBaseUrl}s/$page', origin: origin);

  /// The playlist with this share code, as it is now. Fails with
  /// [ApiErrorKind.notFound] when it is not shared any more.
  Future<SharedPlaylist> playlist(String code) async {
    final body = await _api.post('getSharedPlaylist', {
      'code': code,
    }, idempotent: true);
    final playlist = body['success'];
    if (playlist is! Map<String, dynamic>) {
      throw const ApiException(ApiErrorKind.badResponse);
    }
    return (
      name: readString(playlist['name']),
      songs: await _catalog.songsByIds(readStringList(playlist['songs'])),
    );
  }
}
