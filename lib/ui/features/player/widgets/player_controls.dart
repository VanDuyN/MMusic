import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/features/player/widgets/play_pause_button.dart';
import 'package:provider/provider.dart';

/// Repeat, previous, play, next and shuffle.
class PlayerControls extends StatelessWidget {
  const PlayerControls({super.key});

  @override
  Widget build(BuildContext context) {
    final handler = context.read<SongHandler>();
    return StreamBuilder<PlaybackState>(
      initialData: handler.playbackState.value,
      stream: handler.playbackState,
      builder: (context, snapshot) {
        final repeat = snapshot.requireData.repeatMode;
        final isShuffled =
            snapshot.requireData.shuffleMode != AudioServiceShuffleMode.none;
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
                onPressed: handler.cycleRepeatMode,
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
                isActive: handler.hasPrevious,
                onPressed: handler.skipToPrevious,
              ),
              const PlayPauseButton(size: 56),
              _SkipButton(
                tooltip: 'Bài tiếp theo',
                icon: Icons.skip_next,
                isActive: handler.hasNext,
                onPressed: handler.skipToNext,
              ),
              IconButton(
                tooltip: isShuffled
                    ? 'Phát ngẫu nhiên: bật'
                    : 'Phát ngẫu nhiên: tắt',
                onPressed: handler.toggleShuffle,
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
      },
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
