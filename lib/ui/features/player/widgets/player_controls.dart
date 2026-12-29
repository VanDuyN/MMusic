import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/play_pause_button.dart';

/// Repeat, previous, play, next and shuffle.
class PlayerControls extends ConsumerWidget {
  const PlayerControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(playbackViewModelProvider);
    final viewModel = ref.read(playbackViewModelProvider.notifier);
    final repeat = playback.repeatMode;
    final isShuffled = playback.isShuffled;
    // Scaled down on narrow phones instead of being cut off.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: switch (repeat) {
              AudioServiceRepeatMode.none => context.l10n.repeatOff,
              AudioServiceRepeatMode.one => context.l10n.repeatOne,
              _ => context.l10n.repeatAll,
            },
            onPressed: viewModel.cycleRepeatMode,
            icon: Icon(
              repeat == AudioServiceRepeatMode.one
                  ? Icons.repeat_one
                  : Icons.repeat,
              color: repeat == AudioServiceRepeatMode.none
                  ? AppColors.text
                  : AppColors.primary,
            ),
          ),
          _SkipButton(
            tooltip: context.l10n.previousSong,
            icon: Icons.skip_previous,
            isActive: playback.hasPrevious,
            onPressed: viewModel.skipToPrevious,
          ),
          const PlayPauseButton(size: 56),
          _SkipButton(
            tooltip: context.l10n.nextSong,
            icon: Icons.skip_next,
            isActive: playback.hasNext,
            onPressed: viewModel.skipToNext,
          ),
          IconButton(
            tooltip: isShuffled
                ? context.l10n.shuffleOn
                : context.l10n.shuffleOff,
            onPressed: viewModel.toggleShuffle,
            icon: Image.asset(
              'assets/img/shuffle.png',
              color: isShuffled ? AppColors.primary : AppColors.text,
              width: 24,
              height: 30,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({
    required this.tooltip,
    required this.icon,
    required this.isActive,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final bool isActive;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(1),
      width: 60,
      height: 60,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(
          icon,
          size: 40,
          color: isActive ? AppColors.text : AppColors.text28,
        ),
      ),
    );
  }
}
