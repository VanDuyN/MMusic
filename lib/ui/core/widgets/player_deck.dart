import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/theme/app_motion.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/motion.dart';
import 'package:mmusic/ui/core/widgets/play_pause_button.dart';
import 'package:mmusic/ui/core/widgets/song_progress.dart';

/// The current song at the bottom of a screen. Takes no room when nothing has
/// been played; a tap opens the full player.
class PlayerDeck extends ConsumerStatefulWidget {
  const PlayerDeck({super.key});

  @override
  ConsumerState<PlayerDeck> createState() => _PlayerDeckState();
}

class _PlayerDeckState extends ConsumerState<PlayerDeck>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.slide,
    value: 1,
  );
  late final _position = Tween(
    begin: const Offset(0, 1),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.curve));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Comes up with the first song, on the screen the user is looking at.
  void _onSong(MediaItem? previous, MediaItem? song) {
    if (previous != null || song == null || AppMotion.isOff(context)) return;
    if (ModalRoute.of(context)?.isCurrent ?? true) _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<MediaItem?>(
      playbackViewModelProvider.select((it) => it.song),
      _onSong,
    );
    final song = ref.watch(playbackViewModelProvider.select((it) => it.song));
    if (song == null) return const SizedBox.shrink();
    final image = song.artUri?.toString() ?? '';
    return ClipRect(
      child: SlideTransition(
        position: _position,
        child: Material(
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
                  child: Crossfade(
                    child: Artwork(
                      image,
                      key: ValueKey(song.id),
                      width: 56,
                      height: 56,
                    ),
                  ),
                ),
                title: Crossfade(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    song.title,
                    key: ValueKey(song.id),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                subtitle: song.artist == null
                    ? null
                    : Crossfade(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          song.artist!,
                          key: ValueKey(song.id),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                trailing: const PlayPauseButton(size: 32),
              ),
              const SongProgress.line(),
            ],
          ),
        ),
      ),
    );
  }
}
