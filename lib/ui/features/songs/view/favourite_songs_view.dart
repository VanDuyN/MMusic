import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/favourite_button.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';
import 'package:mmusic/ui/core/widgets/song_tile.dart';
import 'package:mmusic/ui/features/songs/view_model/favourite_songs_view_model.dart';

/// The songs the user has marked, newest first.
class FavouriteSongsView extends ConsumerWidget {
  const FavouriteSongsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(favouriteSongsProvider);
    final reload = ref.read(reloadFavouriteSongsProvider);
    return PageScaffold(
      title: context.l10n.favouriteSongs,
      body: value == null
          ? EmptyText(context.l10n.favouritesNeedLogin)
          : LoaderView(
              value: value,
              onRetry: reload,
              emptyText: context.l10n.noFavourites,
              emptyHint: context.l10n.noFavouritesHint,
              builder: (context, songs) => RefreshIndicator(
                onRefresh: reload,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(28, 0, 8, 30),
                  itemCount: songs.length,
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
                      FavouriteButton(songId: songs[index].id, size: 24),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
