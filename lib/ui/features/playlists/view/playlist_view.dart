import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/playlist.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/view_models/playlists_view_model.dart';
import 'package:mmusic/ui/core/widgets/add_to_playlist.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';
import 'package:mmusic/ui/core/widgets/play_all_button.dart';
import 'package:mmusic/ui/core/widgets/removable_list.dart';
import 'package:mmusic/ui/core/widgets/share.dart';
import 'package:mmusic/ui/core/widgets/song_tile.dart';
import 'package:mmusic/ui/features/playlists/view_model/playlist_songs_view_model.dart';

/// The songs of one playlist. A long press on a row lets it be moved.
class PlaylistView extends ConsumerWidget {
  const PlaylistView({super.key, required this.id});

  final String id;

  Future<void> _rename(
    BuildContext context,
    WidgetRef ref,
    Playlist playlist,
  ) => showDialog<bool>(
    context: context,
    builder: (context) => PlaylistNameDialog(
      title: context.l10n.renamePlaylist,
      initialName: playlist.name,
      onSave: (name) =>
          ref.read(playlistsViewModelProvider.notifier).rename(playlist, name),
    ),
  );

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Playlist playlist,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.deletePlaylistQuestion),
        content: Text(context.l10n.deletePlaylistBody(playlist.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(context.l10n.deleteForGood),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(playlistsViewModelProvider.notifier).delete(playlist);
      if (context.mounted) context.pop();
    } on ApiException catch (error) {
      if (context.mounted) showNotice(context, describeError(context, error));
    }
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    Playlist playlist,
    Song song,
  ) async {
    // Outlives this screen: the user can undo from the next one.
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.songRemoved(song.name);
    try {
      final putBack = await ref
          .read(playlistsViewModelProvider.notifier)
          .removeSong(playlist, song.id);
      if (!messenger.mounted) return;
      showNoticeOn(
        messenger,
        message,
        onUndo: () => _putBack(messenger, putBack),
      );
    } on ApiException catch (error) {
      if (context.mounted) showNotice(context, describeError(context, error));
    }
  }

  static Future<void> _putBack(
    ScaffoldMessengerState messenger,
    Future<void> Function() putBack,
  ) async {
    try {
      await putBack();
    } on ApiException catch (error) {
      if (messenger.mounted) {
        showNoticeOn(messenger, describeError(messenger.context, error));
      }
    }
  }

  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
    Playlist playlist,
    List<Song> songs,
    int from,
    int to,
  ) async {
    final others = [...songs]..removeAt(from);
    try {
      await ref
          .read(playlistsViewModelProvider.notifier)
          .moveSong(
            playlist,
            songs[from].id,
            // Named by its neighbour: the playlist can have songs that are not
            // on screen, because they left the catalogue.
            before: others.elementAtOrNull(to)?.id,
          );
    } on ApiException catch (error) {
      if (context.mounted) showNotice(context, describeError(context, error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlist = ref.watch(playlistProvider(id));
    final reload = ref.watch(reloadPlaylistProvider);
    return PageScaffold(
      title: playlist?.name ?? context.l10n.playlists,
      actions: [
        if (playlist != null) ...[
          SharePlaylistButton(playlist: playlist),
          IconButton(
            tooltip: context.l10n.renamePlaylist,
            onPressed: () => _rename(context, ref, playlist),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: context.l10n.deletePlaylist,
            onPressed: () => _delete(context, ref, playlist),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ],
      body: LoaderView(
        value: ref.watch(playlistSongsProvider(id)),
        onRetry: () => reload().ignore(),
        buildsEmpty: true,
        builder: (context, songs) => RefreshIndicator(
          onRefresh: () => refreshWithNotice(context, reload),
          child: RemovableList(
            items: songs,
            empty: playlist == null
                ? EmptyText(context.l10n.playlistGone)
                : EmptyText(
                    context.l10n.emptyPlaylist,
                    hint: context.l10n.emptyPlaylistHint,
                  ),
            keyOf: (song) => ValueKey(song.id),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(28, 0, 8, 30),
            header: Padding(
              padding: const EdgeInsets.only(right: 20, bottom: 8),
              child: Center(child: PlayAllButton(songs)),
            ),
            onReorder: (from, to) {
              if (playlist == null) return;
              _move(context, ref, playlist, songs, from, to);
            },
            itemBuilder: (context, index) => Row(
              children: [
                Expanded(
                  child: SongTile(
                    song: songs[index],
                    onTap: () => ref
                        .read(playbackViewModelProvider.notifier)
                        .playSongs(songs, index: index),
                  ),
                ),
                if (playlist != null)
                  IconButton(
                    tooltip: context.l10n.removeFromPlaylist,
                    onPressed: () =>
                        _remove(context, ref, playlist, songs[index]),
                    icon: const Icon(
                      Icons.remove_circle_outline,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
