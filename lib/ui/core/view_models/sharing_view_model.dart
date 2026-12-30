import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/playlist.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/data/repositories/playlists_repository.dart';
import 'package:mmusic/data/repositories/sharing_repository.dart';

final sharingViewModelProvider = Provider<SharingViewModel>(
  SharingViewModel.new,
);

/// Sends links. Both ways to send give false when the link was copied instead.
class SharingViewModel {
  SharingViewModel(this._ref);

  final Ref _ref;

  Future<bool> sendSong(Song song, {Rect? origin}) =>
      _ref.read(sharingRepositoryProvider).sendSong(song, origin: origin);

  /// Shares the playlist first when it is not yet. Throws an [ApiException]
  /// when the server refuses that.
  Future<bool> sendPlaylist(Playlist playlist, {Rect? origin}) async {
    final code =
        playlist.shareCode ??
        await _ref
            .read(playlistsRepositoryProvider.notifier)
            .share(playlist.id);
    return _ref
        .read(sharingRepositoryProvider)
        .sendPlaylist(playlist.name, code, origin: origin);
  }

  /// Closes the links that were sent.
  Future<void> stopSharing(Playlist playlist) =>
      _ref.read(playlistsRepositoryProvider.notifier).stopSharing(playlist.id);
}
