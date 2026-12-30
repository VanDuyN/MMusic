import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';
import 'package:mmusic/ui/core/widgets/song_tile.dart';
import 'package:mmusic/ui/features/playlists/view_model/shared_playlist_view_model.dart';

/// Somebody's playlist, opened from a link. It can be played, not changed.
class SharedPlaylistView extends ConsumerWidget {
  const SharedPlaylistView({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = sharedPlaylistProvider(code);
    final value = ref.watch(provider);
    return PageScaffold(
      title: value.value?.name ?? context.l10n.sharedPlaylist,
      body: switch (value.error) {
        // The link is too old or was cut off, so asking again is no use.
        ApiException(kind: ApiErrorKind.notFound || ApiErrorKind.rejected) =>
          EmptyText(context.l10n.playlistNotShared),
        _ => LoaderView(
          value: value.whenData((playlist) => playlist.songs),
          onRetry: () => ref.invalidate(provider),
          emptyText: context.l10n.emptyPlaylist,
          builder: (context, songs) => RefreshIndicator(
            onRefresh: () =>
                refreshWithNotice(context, () => ref.refresh(provider.future)),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 30),
              itemCount: songs.length,
              itemBuilder: (context, index) => SongTile(
                song: songs[index],
                onTap: () => ref
                    .read(playbackViewModelProvider.notifier)
                    .playSongs(songs, index: index),
              ),
            ),
          ),
        ),
      },
    );
  }
}
