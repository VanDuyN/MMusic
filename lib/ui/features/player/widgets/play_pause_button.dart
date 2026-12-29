import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';

/// Shows a spinner instead of an icon while the song is loading.
class PlayPauseButton extends ConsumerWidget {
  const PlayPauseButton({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:isPlaying, :isWaiting) = ref.watch(
      playbackViewModelProvider.select(
        (it) => (isPlaying: it.isPlaying, isWaiting: it.isWaiting),
      ),
    );
    return Container(
      width: size * 1.5,
      height: size * 1.5,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [TColor.primaryTopIcon, TColor.primaryBottomIcon],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        tooltip: isPlaying ? 'Tạm dừng' : 'Phát',
        onPressed: ref.read(playbackViewModelProvider.notifier).togglePlaying,
        icon: isWaiting
            ? SizedBox.square(
                dimension: size * 0.8,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: TColor.primaryText,
                ),
              )
            : Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_outlined,
                size: size,
                color: TColor.primaryText,
              ),
      ),
    );
  }
}
