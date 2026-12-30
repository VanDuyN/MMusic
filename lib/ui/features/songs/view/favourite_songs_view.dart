import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/favourite_button.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';
import 'package:mmusic/ui/core/widgets/play_all_button.dart';
import 'package:mmusic/ui/core/widgets/removable_list.dart';
import 'package:mmusic/ui/core/widgets/song_tile.dart';
import 'package:mmusic/ui/features/songs/view_model/favourite_songs_view_model.dart';

/// The songs the user has marked, newest first.
class FavouriteSongsView extends ConsumerWidget {
  const FavouriteSongsView({super.key});

  VoidCallback _offerUndo(BuildContext context, WidgetRef ref, Song song) {
    // Outlives this screen: the user can undo from the next one.
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.songRemoved(song.name);
    final undo = ref.read(undoFavouriteRemovalProvider)(song.id);
    return () {
      if (!messenger.mounted) return;
      showNoticeOn(
        messenger,
        message,
        onUndo: () async {
          try {
            await undo();
          } on ApiException catch (error) {
            if (!messenger.mounted) return;
            showNoticeOn(messenger, describeError(messenger.context, error));
          }
        },
      );
    };
  }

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
              buildsEmpty: true,
              builder: (context, songs) => RefreshIndicator(
                onRefresh: reload,
                child: RemovableList(
                  items: songs,
                  empty: EmptyText(
                    context.l10n.noFavourites,
                    hint: context.l10n.noFavouritesHint,
                  ),
                  keyOf: (song) => ValueKey(song.id),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(28, 0, 8, 30),
                  header: Padding(
                    padding: const EdgeInsets.only(right: 20, bottom: 8),
                    child: Center(child: PlayAllButton(songs)),
                  ),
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
                      FavouriteButton(
                        songId: songs[index].id,
                        size: 24,
                        onRemoved: _offerUndo(context, ref, songs[index]),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
