import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/playlist.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/services/api_client.dart';

final playlistsRepositoryProvider =
    AsyncNotifierProvider<PlaylistsRepository, List<Playlist>>(
      PlaylistsRepository.new,
    );

/// The playlists of the logged-in user, newest first; none when logged out.
///
/// Changes show once the server has made them, except for a moved song, which
/// stays where the finger left it. They throw an [ApiException] when the server
/// has not made them.
class PlaylistsRepository extends AsyncNotifier<List<Playlist>> {
  String? _email;

  /// The playlists as the server last sent them.
  final _confirmed = <String, Playlist>{};

  /// How many moves the server still has to answer, by playlist.
  final _moving = <String, int>{};

  /// Ends when the last move has been answered. They are sent one by one: each
  /// place only makes sense in the order the one before it left.
  Future<void> _lastMove = Future.value();

  ApiClient get _api => ref.read(apiClientProvider);

  @override
  Future<List<Playlist>> build() async {
    // Only another account starts this over, not a refreshed profile.
    final email = _email = ref.watch(
      authRepositoryProvider.select((session) => session.user?.email),
    );
    _confirmed.clear();
    if (email == null) return const [];
    final body = await _api.post('getAllPlaylist', {
      'email': email,
    }, idempotent: true);
    final items = body['success'];
    if (items is! List) throw const ApiException(ApiErrorKind.badResponse);
    final playlists = items.map(_read).toList();
    if (!_isStale(email)) {
      _confirmed.addEntries([for (final it in playlists) MapEntry(it.id, it)]);
    }
    return playlists;
  }

  Future<void> reload() {
    ref.invalidateSelf();
    return future;
  }

  /// Not idempotent: a second request would make a second playlist.
  Future<Playlist> create(String name) =>
      _change('createPlaylist', {'name': name}, idempotent: false);

  Future<void> rename(String id, String name) =>
      _change('renamePlaylist', {'id': id, 'name': name});

  Future<void> addSong(String id, String songId) =>
      _change('addSongToPlaylist', {'id': id, 'songId': songId});

  Future<void> removeSong(String id, String songId) =>
      _change('removeSongFromPlaylist', {'id': id, 'songId': songId});

  /// Puts the song in front of the song [before], or last without one.
  Future<void> moveSong(String id, String songId, {String? before}) async {
    final email = _requireEmail();
    final playlist = state.value?.where((it) => it.id == id).firstOrNull;
    if (playlist == null) throw const ApiException(ApiErrorKind.notFound);
    final songIds = [...playlist.songIds]..remove(songId);
    final next = before == null ? -1 : songIds.indexOf(before);
    final to = next < 0 ? songIds.length : next;
    songIds.insert(to, songId);
    _replace(email, playlist.copyWith(songIds: songIds));
    _moving.update(id, (count) => count + 1, ifAbsent: () => 1);
    final move = _lastMove.then((_) async {
      if (_isStale(email)) return;
      await _change('moveSongInPlaylist', {
        'id': id,
        'songId': songId,
        'to': to,
      });
    });
    _lastMove = move.then((_) {}, onError: (_) {});
    try {
      await move;
    } finally {
      final left = _moving[id]! - 1;
      if (left > 0) {
        _moving[id] = left;
      } else {
        _moving.remove(id);
        if (_confirmed[id] case final confirmed?) _replace(email, confirmed);
      }
    }
  }

  /// Lets everybody with the code see the playlist, and gives the code. Asking
  /// again gives the same one.
  Future<String> share(String id) async {
    final shared = await _change('sharePlaylist', {'id': id});
    return shared.shareCode ??
        (throw const ApiException(ApiErrorKind.badResponse));
  }

  /// The code stops working for good.
  Future<void> stopSharing(String id) =>
      _change('stopSharingPlaylist', {'id': id});

  Future<void> delete(String id) async {
    final email = _requireEmail();
    await _api.post('deletePlaylist', {
      'email': email,
      'id': id,
    }, idempotent: true);
    if (!_isStale(email)) _confirmed.remove(id);
    _update(email, (all) => [...all.where((playlist) => playlist.id != id)]);
  }

  /// Sends a change and puts the playlist in the answer in place of the old one.
  Future<Playlist> _change(
    String path,
    Map<String, dynamic> change, {
    bool idempotent = true,
  }) async {
    final email = _requireEmail();
    final Playlist changed;
    try {
      final body = await _api.post(path, {
        'email': email,
        ...change,
      }, idempotent: idempotent);
      changed = _read(body['success']);
    } on ApiException catch (error) {
      // Deleted on another device: what is on screen is out of date.
      if (error.kind == ApiErrorKind.notFound && !_isStale(email)) {
        ref.invalidateSelf();
      }
      rethrow;
    }
    if (!_isStale(email)) _confirmed[changed.id] = changed;
    // Would undo the moves that are still on their way.
    if (!_moving.containsKey(changed.id)) _replace(email, changed);
    return changed;
  }

  /// Shows [changed] in place of the playlist with the same id. A new one comes
  /// first.
  void _replace(String email, Playlist changed) => _update(email, (all) {
    final isKnown = all.any((playlist) => playlist.id == changed.id);
    return [
      if (!isKnown) changed,
      for (final playlist in all)
        playlist.id == changed.id ? changed : playlist,
    ];
  });

  void _update(String email, List<Playlist> Function(List<Playlist> all) next) {
    if (_isStale(email)) return;
    final all = state.value;
    // While the list is being loaded, or after that has failed, the server
    // knows better than a list with only this change.
    if (all == null || state.isLoading) return ref.invalidateSelf();
    state = AsyncData(next(all));
  }

  /// The answer belongs to an account that is no longer logged in.
  bool _isStale(String email) => !ref.mounted || _email != email;

  /// The session can end while a dialog is still open.
  String _requireEmail() =>
      _email ?? (throw const ApiException(ApiErrorKind.unauthorized));

  static Playlist _read(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const ApiException(ApiErrorKind.badResponse);
    }
    try {
      return Playlist.fromJson(json);
    } on FormatException {
      throw const ApiException(ApiErrorKind.badResponse);
    }
  }
}
