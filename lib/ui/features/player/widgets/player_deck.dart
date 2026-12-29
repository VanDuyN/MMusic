import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';
import 'package:mmusic/ui/features/player/view/player_view.dart';
import 'package:mmusic/ui/features/player/widgets/play_pause_button.dart';
import 'package:mmusic/ui/features/player/widgets/song_progress.dart';

/// The current song at the bottom of a screen. Takes no room when nothing has
/// been played; a tap opens the full player.
class PlayerDeck extends ConsumerWidget {
  const PlayerDeck({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(playbackViewModelProvider.select((it) => it.song));
    if (song == null) return const SizedBox.shrink();
    final image = song.artUri?.toString() ?? '';
    return SizedBox(
      height: 80,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Artwork(image),
          ColoredBox(color: TColor.bg.withValues(alpha: 0.5)),
          Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                Expanded(
                  child: ListTile(
                    onTap: () => openPage(context, const PlayerView()),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Artwork(image, width: 60, height: 60),
                    ),
                    title: Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: song.artist == null
                        ? null
                        : Text(
                            song.artist!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                    trailing: const PlayPauseButton(size: 30),
                  ),
                ),
                SongProgress.line(total: song.duration ?? Duration.zero),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
