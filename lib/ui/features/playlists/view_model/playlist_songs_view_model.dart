import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/playlist.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/core/view_models/playlists_view_model.dart';

/// The playlist with this id; null while loading and when it does not exist.
final playlistProvider = Provider.autoDispose.family<Playlist?, String>(
  (ref, id) => ref
      .watch(playlistsViewModelProvider)
      .value
      ?.where((playlist) => playlist.id == id)
      .firstOrNull,
);

/// Its songs. A song that has left the catalogue is left out.
final playlistSongsProvider = Provider.autoDispose
    .family<AsyncValue<List<Song>>, String>((ref, id) {
      final playlist = ref.watch(playlistProvider(id));
      // Loading or failed; the list of songs goes the same way.
      if (playlist == null) {
        return ref.watch(playlistsViewModelProvider).whenData((_) => const []);
      }
      if (playlist.songIds.isEmpty) return const AsyncData([]);
      return ref.watch(catalogueViewModelProvider).whenData((catalogue) {
        final byId = {for (final song in catalogue.songs) song.id: song};
        return [for (final id in playlist.songIds) ?byId[id]];
      });
    });

/// Asks for whatever is missing again: the playlists, the catalogue, or both.
final reloadPlaylistProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    if (ref.read(catalogueViewModelProvider).hasError) {
      ref.invalidate(catalogueViewModelProvider);
    }
    await ref.read(playlistsViewModelProvider.notifier).reload();
    final playlists = ref.read(playlistsViewModelProvider).value ?? const [];
    await ref.read(catalogueViewModelProvider.notifier).refreshIfMissing([
      for (final playlist in playlists) ...playlist.songIds,
    ]);
  },
);
