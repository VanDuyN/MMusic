import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/theme/app_motion.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/motion.dart';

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
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [AppColors.accentLight, AppColors.accent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        tooltip: isPlaying ? context.l10n.pause : context.l10n.play,
        onPressed: ref.read(playbackViewModelProvider.notifier).togglePlaying,
        icon: Crossfade(
          duration: AppMotion.swap,
          child: isWaiting
              ? SizedBox.square(
                  key: const ValueKey('waiting'),
                  dimension: size * 0.8,
                  child: const CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColors.onAccent,
                  ),
                )
              : Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  key: ValueKey(isPlaying),
                  size: size,
                  color: AppColors.onAccent,
                ),
        ),
      ),
    );
  }
}
