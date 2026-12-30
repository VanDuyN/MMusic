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

  static const _smallestTarget = 48.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(playbackViewModelProvider);
    final viewModel = ref.read(playbackViewModelProvider.notifier);
    final repeat = playback.repeatMode;
    final isShuffled = playback.isShuffled;
    return LayoutBuilder(
      builder: (context, constraints) {
        // On a narrow phone the middle gives way first: every button stays
        // large enough for a finger.
        final width = constraints.maxWidth;
        final play = (width - 4 * _smallestTarget - 16).clamp(64.0, 84.0);
        final skip = ((width - 2 * _smallestTarget - play) / 2).clamp(
          _smallestTarget,
          60.0,
        );
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ModeButton(
              tooltip: switch (repeat) {
                AudioServiceRepeatMode.none => context.l10n.repeatOff,
                AudioServiceRepeatMode.one => context.l10n.repeatOne,
                _ => context.l10n.repeatAll,
              },
              isOn: repeat != AudioServiceRepeatMode.none,
              onPressed: viewModel.cycleRepeatMode,
              icon: Icon(
                repeat == AudioServiceRepeatMode.one
                    ? Icons.repeat_one
                    : Icons.repeat,
              ),
            ),
            _SkipButton(
              // Without a song before this one it starts this one again.
              tooltip: playback.hasPrevious
                  ? context.l10n.previousSong
                  : context.l10n.restartSong,
              icon: Icons.skip_previous,
              size: skip,
              onPressed: viewModel.skipToPrevious,
            ),
            PlayPauseButton(size: play / 1.5),
            _SkipButton(
              tooltip: context.l10n.nextSong,
              icon: Icons.skip_next,
              size: skip,
              onPressed: playback.hasNext ? viewModel.skipToNext : null,
            ),
            _ModeButton(
              tooltip: isShuffled
                  ? context.l10n.shuffleOn
                  : context.l10n.shuffleOff,
              isOn: isShuffled,
              onPressed: viewModel.toggleShuffle,
              icon: const ImageIcon(AssetImage('assets/img/shuffle.png')),
            ),
          ],
        );
      },
    );
  }
}

/// Something that is on or off. A dot says so to those who do not see the
/// colour.
class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.tooltip,
    required this.isOn,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final bool isOn;
  final Widget icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        toggled: isOn,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            IconButton(
              tooltip: tooltip,
              onPressed: onPressed,
              color: isOn ? AppColors.accent : AppColors.text,
              icon: icon,
            ),
            if (isOn)
              const Positioned(
                bottom: 4,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(dimension: 4),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({
    required this.tooltip,
    required this.icon,
    required this.size,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final double size;

  /// Null when there is nowhere to go.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        iconSize: 40,
        color: AppColors.text,
        disabledColor: AppColors.disabled,
        icon: Icon(icon),
      ),
    );
  }
}
