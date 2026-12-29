import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/features/player/widgets/play_pause_button.dart';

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
              AudioServiceRepeatMode.none => 'Lặp lại: tắt',
              AudioServiceRepeatMode.one => 'Lặp lại: một bài',
              _ => 'Lặp lại: tất cả',
            },
            onPressed: viewModel.cycleRepeatMode,
            icon: Icon(
              repeat == AudioServiceRepeatMode.one
                  ? Icons.repeat_one
                  : Icons.repeat,
              color: repeat == AudioServiceRepeatMode.none
                  ? TColor.primaryText
                  : TColor.primary,
            ),
          ),
          _SkipButton(
            tooltip: 'Bài trước',
            icon: Icons.skip_previous,
            isActive: playback.hasPrevious,
            onPressed: viewModel.skipToPrevious,
          ),
          const PlayPauseButton(size: 56),
          _SkipButton(
            tooltip: 'Bài tiếp theo',
            icon: Icons.skip_next,
            isActive: playback.hasNext,
            onPressed: viewModel.skipToNext,
          ),
          IconButton(
            tooltip: isShuffled
                ? 'Phát ngẫu nhiên: bật'
                : 'Phát ngẫu nhiên: tắt',
            onPressed: viewModel.toggleShuffle,
            icon: Image.asset(
              'assets/img/shuffle.png',
              color: isShuffled ? TColor.primary : TColor.primaryText,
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
          color: isActive ? TColor.primaryText : TColor.primaryText28,
        ),
      ),
    );
  }
}
