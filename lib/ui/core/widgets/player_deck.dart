import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/play_pause_button.dart';
import 'package:mmusic/ui/core/widgets/song_progress.dart';

/// The current song at the bottom of a screen. Takes no room when nothing has
/// been played; a tap opens the full player.
class PlayerDeck extends ConsumerWidget {
  const PlayerDeck({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(playbackViewModelProvider.select((it) => it.song));
    if (song == null) return const SizedBox.shrink();
    final image = song.artUri?.toString() ?? '';
    return Material(
      color: AppColors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            // Grows with the size of the phone's text.
            minTileHeight: 78,
            onTap: () => context.push<void>(Routes.player),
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
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
            trailing: const PlayPauseButton(size: 32),
          ),
          const SongProgress.line(),
        ],
      ),
    );
  }
}
